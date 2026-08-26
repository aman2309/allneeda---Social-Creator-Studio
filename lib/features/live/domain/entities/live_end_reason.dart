/// Why a Live session's termination was triggered. Threaded through every
/// termination path purely for logging/traceability, so a single vocabulary
/// exists across host and viewer/co-host code instead of ad hoc debug
/// strings — this is what makes "did this end because of X" answerable from
/// logs during a real force-kill/background test.
enum LiveEndReason {
  /// Host tapped "End Live".
  hostManualEnd,

  /// Host app was backgrounded (paused/inactive) and never returned within
  /// [HostLiveLifecycleCoordinator.backgroundGracePeriod]. Best-effort:
  /// requires the Dart VM to still be running to fire.
  hostBackgroundTimeout,

  /// `AppLifecycleState.detached` fired. Best-effort only — a genuine
  /// OS/user force-kill, crash, or OOM-kill frequently tears the process
  /// down without ever delivering this callback. The authoritative fix for
  /// that case is a server-side presence TTL (see
  /// LIVE_LIFECYCLE_BACKEND_REQUIREMENTS.md), not this reason.
  hostForceKilled,

  /// Host's Live socket disconnected while the app stayed foregrounded and
  /// never reconnected within the connectivity grace period.
  hostNetworkTimeout,

  /// Viewer/co-host: backend told us the Live ended (socket `live:ended`,
  /// a terminal `live:state-changed`, or a terminal `live:session-snapshot`).
  serverEnded,

  /// Viewer/co-host: the REST reconciliation fallback discovered the
  /// backend had already marked the Live ended.
  sessionExpired,
}
