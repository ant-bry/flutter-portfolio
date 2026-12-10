import 'package:dio/dio.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:portfolio/core/network/api_exception.dart';

void main() {
  final request = RequestOptions(
    path: '/api/portfolio',
    baseUrl: 'https://api.test',
  );

  DioException badResponse(int status, [Object? body]) => DioException(
    requestOptions: request,
    type: DioExceptionType.badResponse,
    response: Response<Object?>(
      requestOptions: request,
      statusCode: status,
      data: body,
    ),
  );

  group('ApiException.fromDioException', () {
    test('timeouts become RequestTimeoutException', () {
      for (final exception in [
        DioException.connectionTimeout(
          timeout: const Duration(seconds: 1),
          requestOptions: request,
        ),
        DioException.receiveTimeout(
          timeout: const Duration(seconds: 1),
          requestOptions: request,
        ),
        DioException.sendTimeout(
          timeout: const Duration(seconds: 1),
          requestOptions: request,
        ),
      ]) {
        expect(
          ApiException.fromDioException(exception),
          isA<RequestTimeoutException>(),
        );
      }
    });

    test('connection and certificate errors become NoConnectionException', () {
      expect(
        ApiException.fromDioException(
          DioException.connectionError(
            requestOptions: request,
            reason: 'refused',
          ),
        ),
        isA<NoConnectionException>(),
      );
      expect(
        ApiException.fromDioException(
          DioException.badCertificate(requestOptions: request),
        ),
        isA<NoConnectionException>(),
      );
    });

    test('5xx becomes ServerErrorException with the status', () {
      final exception = ApiException.fromDioException(badResponse(503));
      expect(
        exception,
        isA<ServerErrorException>().having((e) => e.statusCode, 'status', 503),
      );
    });

    test('4xx becomes ClientErrorException with the API error code', () {
      final exception = ApiException.fromDioException(
        badResponse(404, {
          'error': {'code': 'NOT_FOUND', 'message': 'Route not found'},
        }),
      );
      expect(
        exception,
        isA<ClientErrorException>()
            .having((e) => e.statusCode, 'status', 404)
            .having((e) => e.code, 'code', 'NOT_FOUND')
            .having((e) => e.message, 'message', contains('Route not found')),
      );
    });

    test('4xx without the API error body still maps cleanly', () {
      final exception = ApiException.fromDioException(
        badResponse(401, '<html>'),
      );
      expect(
        exception,
        isA<ClientErrorException>().having((e) => e.code, 'code', isNull),
      );
    });

    test('cancellation and unknown errors', () {
      expect(
        ApiException.fromDioException(
          DioException.requestCancelled(requestOptions: request, reason: null),
        ),
        const RequestCancelledException(),
      );
      expect(
        ApiException.fromDioException(
          DioException(requestOptions: request, error: StateError('x')),
        ),
        isA<UnknownApiException>(),
      );
    });
  });

  group('guardApiCall', () {
    test('passes results through', () async {
      expect(await guardApiCall(() async => 42), 42);
    });

    test('translates Dio and format errors, and keeps ApiExceptions', () async {
      await expectLater(
        guardApiCall<void>(
          () => throw DioException.connectionError(
            requestOptions: request,
            reason: 'refused',
          ),
        ),
        throwsA(isA<NoConnectionException>()),
      );
      await expectLater(
        guardApiCall<void>(() => throw const FormatException('Missing "name"')),
        throwsA(
          isA<InvalidResponseException>().having(
            (e) => e.message,
            'message',
            contains('Missing "name"'),
          ),
        ),
      );
      await expectLater(
        guardApiCall<void>(() => throw const ServerErrorException(500, 'boom')),
        throwsA(const ServerErrorException(500, 'boom')),
      );
    });
  });
}
