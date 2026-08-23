import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart' show AppLifecycleState;

import '../../data/models/live_socket_events.dart';
import '../../domain/entities/live_end_reason.dart';

/// Single decision-maker for host-side Live termination triggered by
/// lifecycle/connectivity signals (background timeout, network timeout,
/// best-effort force-kill). Deliberately a plain class, not a widget or
/// `WidgetsBindingObserver` of its own — the owning page forwards
/// `didChangeAppLifecycleState` and host connectivity changes into it, so
/// there is exactly one place deciding "has the host been gone too long,"
/// instead of that decision being split across widgets that could race
/// each other into duplicate/competing termination attempts.
///
/// This is explicitly a *best-effort* client-side mechanism, not the
/// authoritative fix for a genuinely disappeared host process. Dart timers
/// are not guaranteed to run once the OS suspends or kills the process —
/// the backend's own host-presence TTL (see
/// LIVE_LIFECYCLE_BACKEND_REQUIREMENTS.md) is what makes force-kill/crash/
/// OS-kill reliably end the Live; this class only handles the cases where
/// the app process is still alive (backgrounded-but-running, or briefly
/// off the network) and can still execute Dart code.
class HostLiveLifecycleCoordinator {
  HostLiveLifecycleCoordinator({
    required Future<void> Function(LiveEndReason reason) endLiveSession,
    this.backgroundGracePeriod = const Duration(seconds: 60),
    this.networkGracePeriod = const Duration(seconds: 60),
  }) : _endLiveSession = endLiveSession;

  /// How long the host app may sit backgrounded (`paused`/`inactive`)
  /// before this coordinator gives up and ends the Live. 60s: generous
  /// enough to survive a phone call, app-switch, or brief distraction;
  /// short enough that viewers aren't stuck looking at a frozen host for
  /// long. Deliberately kept *shorter* than the documented backend TTL
  /// (90s, see LIVE_LIFECYCLE_BACKEND_REQUIREMENTS.md) so this client-side
  /// timer is never stricter than a backend that would still consider the
  /// session recoverable.
  final Duration backgroundGracePeriod;

  /// Same rationale as [backgroundGracePeriod], for the host's own Live
  /// socket disconnecting while the app stays foregrounded (network loss,
  /// not backgrounding). Kept as an independently-tunable constant even
  /// though it currently defaults to the same value.
  final Duration networkGracePeriod;

  final Future<void> Function(LiveEndReason reason) _endLiveSession;

  Timer? _backgroundGraceTimer;
  Timer? _connectivityGraceTimer;

  /// Guards against arming the connectivity timer during the normal
  /// startup race, where Agora may already report `isStreaming`/recording
  /// before the socket's initial `initSocket`/`joinLiveRoom` handshake has
  /// completed — at that point `connectionState` is still sitting at its
  /// default `disconnected`, which is not a real network-loss signal.
  /// Only a `connected` → `disconnected` transition (i.e. after we've
  /// actually seen a successful connection at least once) is treated as
  /// meaningful.
  bool _hasConnectedOnce = false;

  @visibleForTesting
  bool get isBackgroundGraceActive => _backgroundGraceTimer != null;
  @visibleForTesting
  bool get isConnectivityGraceActive => _connectivityGraceTimer != null;

  /// Forward every `didChangeAppLifecycleState` call here. [isHostLive]
  /// is the caller's current "is there actually a Live session to protect
  /// right now" check (e.g. `provider.isRecording || liveStreamingService.isStreaming`).
  void onAppLifecycleStateChanged(
    AppLifecycleState state, {
    required bool isHostLive,
  }) {
    switch (state) {
      case AppLifecycleState.detached:
        // Best-effort: `detached` requires the Dart VM to still be running
        // to fire at all, so this cannot be relied on for a genuine
        // force-kill/OOM-kill/crash. That case is covered server-side by
        // the presence TTL, not by this callback — see class doc comment.
        _cancelBackgroundGrace();
        if (isHostLive) {
          unawaited(_endLiveSession(LiveEndReason.hostForceKilled));
        }
        break;
      case AppLifecycleState.paused:
      case AppLifecycleState.inactive:
        // Starting the grace timer on `inactive` too (not just `paused`)
        // means a brief system-dialog/incoming-call/app-switcher blip just
        // starts-then-cancels this timer within milliseconds once
        // `resumed` follows — it never actually ends the Live unless the
        // host stays away for the *full* grace period, regardless of
        // which state kicked the timer off. This deliberately doesn't try
        // to distinguish "a real background" from "a transient inactive"
        // any more precisely than that, since `resumed` correctly cancels
        // either way.
        if (isHostLive) _startBackgroundGrace();
        break;
      case AppLifecycleState.resumed:
        _cancelBackgroundGrace();
        break;
      case AppLifecycleState.hidden:
        break;
    }
  }

  /// Forward every host-side `SocialMediaLiveProvider.connectionState`
  /// change here. Independent of app lifecycle — this covers the host
  /// losing network while still actively foregrounded and looking at the
  /// Live screen (app-lifecycle callbacks alone never fire for that case).
  void onHostConnectivityChanged(
    LiveSocketConnectionState state, {
    required bool isHostLive,
  }) {
    if (state == LiveSocketConnectionState.connected) {
      _hasConnectedOnce = true;
      _cancelConnectivityGrace();
      return;
    }
    if (state == LiveSocketConnectionState.disconnected &&
        isHostLive &&
        _hasConnectedOnce) {
      _startConnectivityGrace();
    }
  }

  void _startBackgroundGrace() {
    if (_backgroundGraceTimer != null) return;
    debugPrint(
      '[LIVE_LIFECYCLE][BACKGROUND_GRACE_START] period=$backgroundGracePeriod',
    );
    _backgroundGraceTimer = Timer(backgroundGracePeriod, () {
      _backgroundGraceTimer = null;
      debugPrint('[LIVE_LIFECYCLE][BACKGROUND_GRACE_EXPIRED]');
      unawaited(_endLiveSession(LiveEndReason.hostBackgroundTimeout));
    });
  }

  void _cancelBackgroundGrace() {
    if (_backgroundGraceTimer == null) return;
    debugPrint('[LIVE_LIFECYCLE][BACKGROUND_GRACE_CANCELLED]');
    _backgroundGraceTimer!.cancel();
    _backgroundGraceTimer = null;
  }

  void _startConnectivityGrace() {
    if (_connectivityGraceTimer != null) return;
    debugPrint(
      '[LIVE_LIFECYCLE][NETWORK_GRACE_START] period=$networkGracePeriod',
    );
    _connectivityGraceTimer = Timer(networkGracePeriod, () {
      _connectivityGraceTimer = null;
      debugPrint('[LIVE_LIFECYCLE][NETWORK_GRACE_EXPIRED]');
      unawaited(_endLiveSession(LiveEndReason.hostNetworkTimeout));
    });
  }

  void _cancelConnectivityGrace() {
    if (_connectivityGraceTimer == null) return;
    debugPrint('[LIVE_LIFECYCLE][NETWORK_GRACE_CANCELLED]');
    _connectivityGraceTimer!.cancel();
    _connectivityGraceTimer = null;
  }

  /// Cancels both timers. Call from the owning page's `dispose()`.
  void dispose() {
    _cancelBackgroundGrace();
    _cancelConnectivityGrace();
  }
}
