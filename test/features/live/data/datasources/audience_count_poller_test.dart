import 'dart:async';

import 'package:dio/dio.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mr_amani_customer_app/features/live/data/datasources/audience_count_poller.dart';

/// A hand-rolled fake instead of a Mockito-generated mock: `Dio.get` is
/// generic (`get<T>`), and Mockito's `any` matcher needs `build_runner`
/// code-generation to type-check against generic methods — not worth
/// pulling in for a single test file. `Fake` gives every other member a
/// "not stubbed" default (throws if called), and we only need `get`.
class _FakeDio extends Fake implements Dio {
  final List<String> requestedUrls = [];
  Future<Response<dynamic>> Function(String path) onGet = (_) async {
    throw StateError('onGet not stubbed');
  };

  @override
  Future<Response<T>> get<T>(
    String path, {
    Object? data,
    Map<String, dynamic>? queryParameters,
    Options? options,
    CancelToken? cancelToken,
    ProgressCallback? onReceiveProgress,
  }) async {
    requestedUrls.add(path);
    return await onGet(path) as Response<T>;
  }
}

Response<dynamic> _successResponse(int count) {
  return Response(
    requestOptions: RequestOptions(path: '/x'),
    statusCode: 200,
    data: {
      'success': true,
      'data': {'joinedUserCount': count},
    },
  );
}

void main() {
  group('AudienceCountPoller', () {
    late _FakeDio dio;
    late AudienceCountPoller poller;

    setUp(() {
      dio = _FakeDio();
      poller = AudienceCountPoller(dio: dio);
    });

    // start() creates a real Timer.periodic; make sure it's always
    // cancelled so no test leaves a pending timer behind.
    tearDown(() => poller.stop());

    test('does nothing when no live id is available yet', () {
      poller.start(
        liveId: () => null,
        liveMongoId: () => null,
        onCountChanged: (_) {},
      );

      expect(dio.requestedUrls, isEmpty);
    });

    test('reports the fetched count once it changes', () async {
      dio.onGet = (_) async => _successResponse(5);

      final reported = <int>[];
      poller.start(
        liveId: () => 42,
        liveMongoId: () => null,
        onCountChanged: reported.add,
      );

      // start() fires the initial fetch unawaited; let it resolve.
      await Future<void>.delayed(Duration.zero);

      expect(poller.count, 5);
      expect(reported, [5]);
    });

    test(
      'does not call onCountChanged again when the count is unchanged',
      () async {
        dio.onGet = (_) async => _successResponse(5);

        final reported = <int>[];
        poller.start(
          liveId: () => 42,
          liveMongoId: () => null,
          onCountChanged: reported.add,
        );
        await Future<void>.delayed(Duration.zero);
        expect(reported, [5]);

        // A second start() (simulating a restart with the same session) with
        // the same backend count must not re-notify.
        poller.start(
          liveId: () => 42,
          liveMongoId: () => null,
          onCountChanged: reported.add,
        );
        await Future<void>.delayed(Duration.zero);

        expect(reported, [
          5,
        ], reason: 'unchanged count should not re-fire onCountChanged');
      },
    );

    test('stop() resets the count and cancels the timer', () async {
      dio.onGet = (_) async => _successResponse(5);

      poller.start(
        liveId: () => 42,
        liveMongoId: () => null,
        onCountChanged: (_) {},
      );
      await Future<void>.delayed(Duration.zero);
      expect(poller.count, 5);

      poller.stop();
      expect(poller.count, 0);
    });

    test(
      'a fetch already in flight when stop() is called cannot resurrect a stale count',
      () async {
        // A completer-backed future lets the test control exactly when the
        // "network" call resolves, so it can land *after* stop() runs.
        final firstCallCompleter = Completer<Response<dynamic>>();
        var callCount = 0;
        dio.onGet = (_) {
          callCount++;
          return callCount == 1
              ? firstCallCompleter.future
              : Future.value(_successResponse(0));
        };

        final reported = <int>[];
        poller.start(
          liveId: () => 42,
          liveMongoId: () => null,
          onCountChanged: reported.add,
        );

        // The initial fetch is now in flight (awaiting firstCallCompleter).
        poller.stop();
        expect(poller.count, 0);

        // Now let the stale, in-flight fetch resolve.
        firstCallCompleter.complete(_successResponse(7));
        await Future<void>.delayed(Duration.zero);

        expect(
          poller.count,
          0,
          reason:
              'a fetch started before stop() must not overwrite the reset count',
        );
        expect(
          reported,
          isEmpty,
          reason: 'onCountChanged must not fire for a stale generation',
        );
      },
    );
  });
}
