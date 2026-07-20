import 'package:flutter_test/flutter_test.dart';
import 'package:mr_amani_customer_app/features/live/domain/entities/live_session_clock.dart';

void main() {
  test('paused clock remains frozen', () {
    final now = DateTime.now();
    final clock = LiveSessionClock(
      startedAt: now.subtract(const Duration(minutes: 2)),
      pausedAt: now,
      serverDuration: const Duration(minutes: 2),
      synchronizedAt: now,
      isRunning: false,
    );

    expect(clock.currentDuration, const Duration(minutes: 2));
  });

  test('resume can explicitly clear pausedAt', () {
    final now = DateTime.now();
    final paused = LiveSessionClock(
      startedAt: now.subtract(const Duration(minutes: 2)),
      pausedAt: now,
      serverDuration: const Duration(minutes: 2),
      synchronizedAt: now,
      isRunning: false,
    );

    final resumed = paused.copyWith(
      clearPausedAt: true,
      synchronizedAt: now,
      isRunning: true,
    );

    expect(resumed.pausedAt, isNull);
    expect(resumed.isRunning, isTrue);
  });
}
