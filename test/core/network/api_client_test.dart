import 'package:dio/dio.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:portfolio/core/network/api_client.dart';
import 'package:portfolio/core/network/interceptors/logging_interceptor.dart';
import 'package:portfolio/core/network/interceptors/retry_interceptor.dart';

import '../../helpers/helpers.dart';

void main() {
  group('createApiClient', () {
    test('is configured for the JSON API', () {
      final dio = createApiClient(
        baseUrl: 'https://api.test',
        enableLogging: true,
      );

      expect(dio.options.baseUrl, 'https://api.test');
      expect(dio.options.connectTimeout, isNotNull);
      expect(dio.options.receiveTimeout, isNotNull);
      expect(dio.options.responseType, ResponseType.json);
      expect(dio.options.headers[Headers.acceptHeader], 'application/json');
      expect(dio.interceptors.whereType<LoggingInterceptor>(), hasLength(1));
      expect(dio.interceptors.whereType<RetryInterceptor>(), hasLength(1));
    });

    test('logging is opt-in', () {
      final dio = createApiClient(baseUrl: 'https://api.test');
      expect(dio.interceptors.whereType<LoggingInterceptor>(), isEmpty);
    });
  });

  group('resolveApiBaseUrl', () {
    test('points the Android emulator at the host machine', () {
      for (final url in ['http://localhost:3000', 'http://127.0.0.1:3000']) {
        expect(
          resolveApiBaseUrl(
            url,
            platform: TargetPlatform.android,
            isWeb: false,
          ),
          'http://10.0.2.2:3000',
        );
      }
    });

    test('leaves real hosts, other platforms and the web alone', () {
      expect(
        resolveApiBaseUrl(
          'https://api.example.dev',
          platform: TargetPlatform.android,
          isWeb: false,
        ),
        'https://api.example.dev',
      );
      expect(
        resolveApiBaseUrl(
          'http://localhost:3000',
          platform: TargetPlatform.iOS,
          isWeb: false,
        ),
        'http://localhost:3000',
      );
      expect(
        resolveApiBaseUrl(
          'http://localhost:3000',
          platform: TargetPlatform.android,
          isWeb: true,
        ),
        'http://localhost:3000',
      );
    });
  });

  group('LoggingInterceptor', () {
    test('logs one line per request and outcome', () async {
      final lines = <String>[];
      final dio = Dio(BaseOptions(baseUrl: 'https://api.test'))
        ..httpClientAdapter = FakeHttpAdapter([
          jsonReply({'ok': true}),
          errorReply(404),
        ])
        ..interceptors.add(LoggingInterceptor(log: lines.add));

      await dio.get<Object?>('/a');
      await expectLater(dio.get<Object?>('/b'), throwsA(isA<DioException>()));

      expect(lines, [
        '→ GET https://api.test/a',
        matches(RegExp(r'^← 200 GET https://api.test/a \(\d+ ms\)$')),
        '→ GET https://api.test/b',
        matches(RegExp(r'^✕ 404 GET https://api.test/b \(\d+ ms\)$')),
      ]);
    });
  });
}
