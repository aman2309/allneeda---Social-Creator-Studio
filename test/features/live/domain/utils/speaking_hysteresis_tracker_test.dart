import 'package:flutter_test/flutter_test.dart';
import 'package:mr_amani_customer_app/features/live/domain/utils/speaking_hysteresis_tracker.dart';

void main() {
  group('SpeakingHysteresisTracker', () {
    test(
      'marks a uid speaking immediately once volume crosses the threshold',
      () {
        final tracker = SpeakingHysteresisTracker();
        final changes = <(int, bool)>[];

        tracker.recordVolume(1, 50, 1000);
        tracker.apply(
          1000,
          (uid, isSpeaking) => changes.add((uid, isSpeaking)),
        );

        expect(tracker.speakingUids, {1});
        expect(changes, [(1, true)]);
      },
    );

    test('does not flag a uid whose volume stays under the threshold', () {
      final tracker = SpeakingHysteresisTracker(volumeThreshold: 20);
      final changes = <(int, bool)>[];

      tracker.recordVolume(1, 5, 1000);
      tracker.apply(1000, (uid, isSpeaking) => changes.add((uid, isSpeaking)));

      expect(tracker.speakingUids, isEmpty);
      expect(changes, isEmpty);
    });

    test('keeps a uid speaking through a brief quiet gap under holdMs', () {
      final tracker = SpeakingHysteresisTracker(holdMs: 700);
      final changes = <(int, bool)>[];
      void record(int uid, bool speaking) => changes.add((uid, speaking));

      tracker.recordVolume(1, 50, 0);
      tracker.apply(0, record);
      expect(tracker.speakingUids, {1});

      // No new loud sample, but still within the hold window.
      tracker.apply(500, record);
      expect(tracker.speakingUids, {
        1,
      }, reason: 'should still be speaking within holdMs');
      expect(changes, [
        (1, true),
      ], reason: 'no duplicate "started speaking" event');
    });

    test('clears speaking once quiet for longer than holdMs, exactly once', () {
      final tracker = SpeakingHysteresisTracker(holdMs: 700);
      final changes = <(int, bool)>[];
      void record(int uid, bool speaking) => changes.add((uid, speaking));

      tracker.recordVolume(1, 50, 0);
      tracker.apply(0, record);
      expect(tracker.speakingUids, {1});

      tracker.apply(800, record); // 800ms quiet > 700ms hold
      expect(tracker.speakingUids, isEmpty);

      tracker.apply(1500, record); // still quiet — must not re-fire "stopped"
      expect(
        changes,
        [(1, true), (1, false)],
        reason:
            'stopped-speaking should fire exactly once, not on every subsequent tick',
      );
    });

    test(
      'purges stale entries so the internal maps do not grow unboundedly',
      () {
        final tracker = SpeakingHysteresisTracker(holdMs: 700, staleMs: 5000);
        final changes = <(int, bool)>[];
        void record(int uid, bool speaking) => changes.add((uid, speaking));

        tracker.recordVolume(1, 50, 0);
        tracker.apply(0, record);

        // Long past both holdMs and staleMs with no further loud samples.
        tracker.apply(6000, record);

        expect(tracker.speakingUids, isEmpty);
        // Re-triggering loud at a much later timestamp must behave as a fresh
        // speaking event, proving the stale entry was actually removed rather
        // than lingering with a huge quietFor forever.
        changes.clear();
        tracker.recordVolume(1, 50, 6100);
        tracker.apply(6100, record);
        expect(changes, [(1, true)]);
      },
    );

    test('tracks multiple uids independently', () {
      final tracker = SpeakingHysteresisTracker(holdMs: 700);
      final changes = <(int, bool)>[];
      void record(int uid, bool speaking) => changes.add((uid, speaking));

      tracker.recordVolume(1, 50, 0);
      tracker.recordVolume(2, 50, 0);
      tracker.apply(0, record);
      expect(tracker.speakingUids, {1, 2});

      // Only uid 1 stays loud; uid 2 goes quiet past the hold window.
      tracker.recordVolume(1, 50, 800);
      tracker.apply(800, record);

      expect(tracker.speakingUids, {1});
      expect(changes, containsAll([(2, false)]));
      expect(changes, isNot(contains((1, false))));
    });

    test('clear() resets speaking state and lets a uid restart cleanly', () {
      final tracker = SpeakingHysteresisTracker();
      final changes = <(int, bool)>[];
      void record(int uid, bool speaking) => changes.add((uid, speaking));

      tracker.recordVolume(1, 50, 0);
      tracker.apply(0, record);
      expect(tracker.speakingUids, {1});

      tracker.clear();
      expect(tracker.speakingUids, isEmpty);

      changes.clear();
      tracker.recordVolume(1, 50, 100);
      tracker.apply(100, record);
      expect(changes, [(1, true)]);
    });
  });
}
