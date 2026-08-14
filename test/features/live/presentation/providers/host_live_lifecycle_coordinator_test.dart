import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mr_amani_customer_app/features/live/data/models/live_socket_events.dart';
import 'package:mr_amani_customer_app/features/live/domain/entities/live_end_reason.dart';
import 'package:mr_amani_customer_app/features/live/presentation/providers/host_live_lifecycle_coordinator.dart';

// Uses short real Durations + short real waits (matching this repo's
// existing AudienceCountPoller test style) rather than a virtual clock -
// simpler, and the grace periods here are just constructor params, so
// there's no need to fake time to exercise the real timer behavior.
void main() {
  group('HostLiveLifecycleCoordinator', () {
    late List<LiveEndReason> endedReasons;
    late HostLiveLifecycleCoordinator coordinator;

    setUp(() {
      endedReasons = [];
      coordinator = HostLiveLifecycleCoordinator(
        backgroundGracePeriod: const Duration(milliseconds: 20),
        networkGracePeriod: const Duration(milliseconds: 20),
        endLiveSession: (reason) async {
          endedReasons.add(reason);
        },
      );
    });

    tearDown(() => coordinator.dispose());

    group('app lifecycle - background grace', () {
      test('paused while live starts the grace timer', () {
        coordinator.onAppLifecycleStateChanged(
          AppLifecycleState.paused,
          isHostLive: true,
        );

        expect(coordinator.isBackgroundGraceActive, isTrue);
        expect(endedReasons, isEmpty);
      });

      test('paused while not live does nothing', () async {
        coordinator.onAppLifecycleStateChanged(
          AppLifecycleState.paused,
          isHostLive: false,
        );

        expect(coordinator.isBackgroundGraceActive, isFalse);
        await Future<void>.delayed(const Duration(milliseconds: 80));
        expect(endedReasons, isEmpty);
      });

      test(
        'unrecovered background past the grace period ends the Live with hostBackgroundTimeout',
        () async {
          coordinator.onAppLifecycleStateChanged(
            AppLifecycleState.paused,
            isHostLive: true,
          );

          await Future<void>.delayed(const Duration(milliseconds: 80));

          expect(endedReasons, [LiveEndReason.hostBackgroundTimeout]);
          expect(coordinator.isBackgroundGraceActive, isFalse);
        },
      );

      test(
        'resumed before the grace period cancels it - Live never ends',
        () async {
          coordinator.onAppLifecycleStateChanged(
            AppLifecycleState.paused,
            isHostLive: true,
          );
          coordinator.onAppLifecycleStateChanged(
            AppLifecycleState.resumed,
            isHostLive: true,
          );

          expect(coordinator.isBackgroundGraceActive, isFalse);
          await Future<void>.delayed(const Duration(milliseconds: 80));
          expect(endedReasons, isEmpty);
        },
      );

      test(
        'inactive also starts the grace timer, cancelled by resumed',
        () async {
          // A brief system-dialog/incoming-call `inactive` blip must not end
          // the Live - it only matters if the host never reaches `resumed`.
          coordinator.onAppLifecycleStateChanged(
            AppLifecycleState.inactive,
            isHostLive: true,
          );
          expect(coordinator.isBackgroundGraceActive, isTrue);

          coordinator.onAppLifecycleStateChanged(
            AppLifecycleState.resumed,
            isHostLive: true,
          );
          expect(coordinator.isBackgroundGraceActive, isFalse);

          await Future<void>.delayed(const Duration(milliseconds: 80));
          expect(endedReasons, isEmpty);
        },
      );

      test(
        'repeated background/resume cycles never stack multiple timers',
        () async {
          for (var i = 0; i < 5; i++) {
            coordinator.onAppLifecycleStateChanged(
              AppLifecycleState.paused,
              isHostLive: true,
            );
            coordinator.onAppLifecycleStateChanged(
              AppLifecycleState.inactive,
              isHostLive: true,
            );
            coordinator.onAppLifecycleStateChanged(
              AppLifecycleState.resumed,
              isHostLive: true,
            );
          }

          expect(coordinator.isBackgroundGraceActive, isFalse);
          await Future<void>.delayed(const Duration(milliseconds: 80));
          expect(
            endedReasons,
            isEmpty,
            reason: 'every cycle resumed before the grace period elapsed',
          );
        },
      );
    });

    group('app lifecycle - force kill (detached)', () {
      test(
        'detached while live ends the Live immediately with hostForceKilled',
        () {
          coordinator.onAppLifecycleStateChanged(
            AppLifecycleState.detached,
            isHostLive: true,
          );

          expect(endedReasons, [LiveEndReason.hostForceKilled]);
        },
      );

      test('detached while not live does nothing', () {
        coordinator.onAppLifecycleStateChanged(
          AppLifecycleState.detached,
          isHostLive: false,
        );

        expect(endedReasons, isEmpty);
      });

      test('detached cancels any pending background grace timer', () {
        coordinator.onAppLifecycleStateChanged(
          AppLifecycleState.paused,
          isHostLive: true,
        );
        expect(coordinator.isBackgroundGraceActive, isTrue);

        coordinator.onAppLifecycleStateChanged(
          AppLifecycleState.detached,
          isHostLive: true,
        );

        expect(coordinator.isBackgroundGraceActive, isFalse);
        expect(endedReasons, [LiveEndReason.hostForceKilled]);
      });
    });

    group('host connectivity - network grace', () {
      test('a disconnect before ever connecting does not arm the timer '
          '(avoids a false positive during the normal startup race)', () async {
        coordinator.onHostConnectivityChanged(
          LiveSocketConnectionState.disconnected,
          isHostLive: true,
        );

        expect(coordinator.isConnectivityGraceActive, isFalse);
        await Future<void>.delayed(const Duration(milliseconds: 80));
        expect(endedReasons, isEmpty);
      });

      test(
        'connected then disconnected arms the timer; unrecovered disconnect ends the Live with hostNetworkTimeout',
        () async {
          coordinator.onHostConnectivityChanged(
            LiveSocketConnectionState.connected,
            isHostLive: true,
          );
          coordinator.onHostConnectivityChanged(
            LiveSocketConnectionState.disconnected,
            isHostLive: true,
          );
          expect(coordinator.isConnectivityGraceActive, isTrue);

          await Future<void>.delayed(const Duration(milliseconds: 80));

          expect(endedReasons, [LiveEndReason.hostNetworkTimeout]);
        },
      );

      test(
        'reconnecting before the timeout cancels it - Live never ends',
        () async {
          coordinator.onHostConnectivityChanged(
            LiveSocketConnectionState.connected,
            isHostLive: true,
          );
          coordinator.onHostConnectivityChanged(
            LiveSocketConnectionState.disconnected,
            isHostLive: true,
          );
          coordinator.onHostConnectivityChanged(
            LiveSocketConnectionState.connected,
            isHostLive: true,
          );

          expect(coordinator.isConnectivityGraceActive, isFalse);
          await Future<void>.delayed(const Duration(milliseconds: 80));
          expect(endedReasons, isEmpty);
        },
      );

      test('disconnected while not live does nothing', () async {
        coordinator.onHostConnectivityChanged(
          LiveSocketConnectionState.connected,
          isHostLive: true,
        );
        coordinator.onHostConnectivityChanged(
          LiveSocketConnectionState.disconnected,
          isHostLive: false,
        );

        expect(coordinator.isConnectivityGraceActive, isFalse);
        await Future<void>.delayed(const Duration(milliseconds: 80));
        expect(endedReasons, isEmpty);
      });
    });

    test(
      'independent background and connectivity timers can both fire - '
      'de-duplicating concurrent termination attempts is endLiveSession\'s '
      'job (see AgoraLiveService._isEndingSession), not this coordinator\'s',
      () async {
        coordinator.onAppLifecycleStateChanged(
          AppLifecycleState.paused,
          isHostLive: true,
        );
        coordinator.onHostConnectivityChanged(
          LiveSocketConnectionState.connected,
          isHostLive: true,
        );
        coordinator.onHostConnectivityChanged(
          LiveSocketConnectionState.disconnected,
          isHostLive: true,
        );

        await Future<void>.delayed(const Duration(milliseconds: 80));

        expect(endedReasons.length, 2);
        expect(
          endedReasons,
          containsAll([
            LiveEndReason.hostBackgroundTimeout,
            LiveEndReason.hostNetworkTimeout,
          ]),
        );
      },
    );

    test('dispose() cancels both timers', () async {
      coordinator.onAppLifecycleStateChanged(
        AppLifecycleState.paused,
        isHostLive: true,
      );
      coordinator.onHostConnectivityChanged(
        LiveSocketConnectionState.connected,
        isHostLive: true,
      );
      coordinator.onHostConnectivityChanged(
        LiveSocketConnectionState.disconnected,
        isHostLive: true,
      );

      coordinator.dispose();

      expect(coordinator.isBackgroundGraceActive, isFalse);
      expect(coordinator.isConnectivityGraceActive, isFalse);
      await Future<void>.delayed(const Duration(milliseconds: 80));
      expect(endedReasons, isEmpty);
    });
  });
}
