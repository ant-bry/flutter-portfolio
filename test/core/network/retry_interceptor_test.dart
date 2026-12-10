import 'package:dio/dio.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:portfolio/core/network/api_client.dart';

import '../../helpers/helpers.dart';

void main() {
  group('RetryInterceptor', () {
    late FakeHttpAdapter adapter;

    /// Two instant retries, so three attempts in total.
    Dio client(List<FakeReply> replies) {
      adapter = FakeHttpAdapter(replies);
      return createApiClient(
        baseUrl: 'https://api.test',
        retryDelays: const [Duration.zero, Duration.zero],
        httpClientAdapter: adapter,
      );
    }

    test(
      'retries a dropped connection and returns the eventual answer',
      () async {
        final dio = client([
          connectionRefused(),
          jsonReply({'ok': true}),
        ]);

        final response = await dio.get<Map<String, dynamic>>('/api/portfolio');

        expect(response.data, {'ok': true});
        expect(adapter.requests, hasLength(2));
      },
    );

    test('retries timeouts and 502/503/504', () async {
      final dio = client([
        receiveTimeout(),
        errorReply(503),
        jsonReply({'ok': true}),
      ]);

      await dio.get<Object?>('/api/portfolio');

      expect(adapter.requests, hasLength(3));
    });

    test('gives up after the retry budget', () async {
      final dio = client([
        connectionRefused(),
        connectionRefused(),
        connectionRefused(),
      ]);

      await expectLater(
        dio.get<Object?>('/api/portfolio'),
        throwsA(
          isA<DioException>().having(
            (e) => e.type,
            'type',
            DioExceptionType.connectionError,
          ),
        ),
      );
      expect(adapter.requests, hasLength(3));
    });

    test('does not retry client errors or a plain 500', () async {
      for (final reply in [errorReply(404), errorReply(500)]) {
        final dio = client([reply]);
        await expectLater(
          dio.get<Object?>('/api/portfolio'),
          throwsA(isA<DioException>()),
        );
        expect(adapter.requests, hasLength(1));
      }
    });

    test('never retries a non-idempotent request', () async {
      final dio = client([connectionRefused()]);

      await expectLater(
        dio.post<Object?>('/api/stats', data: {'value': '1'}),
        throwsA(isA<DioException>()),
      );
      expect(adapter.requests, hasLength(1));
    });

    test('stops when the request is cancelled', () async {
      final token = CancelToken();
      adapter = FakeHttpAdapter([connectionRefused()]);
      final dio = createApiClient(
        baseUrl: 'https://api.test',
        retryDelays: const [Duration(milliseconds: 50)],
        httpClientAdapter: adapter,
      );

      final pending = dio.get<Object?>('/api/portfolio', cancelToken: token);
      await Future<void>.delayed(const Duration(milliseconds: 10));
      token.cancel();

      await expectLater(pending, throwsA(isA<DioException>()));
      expect(adapter.requests, hasLength(1));
    });
  });
}
