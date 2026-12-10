import 'dart:developer' as developer;

import 'package:dio/dio.dart';

/// One line per request, response and failure, with timings:
///
/// ```text
/// [api] → GET http://localhost:3000/api/portfolio
/// [api] ← 200 GET http://localhost:3000/api/portfolio (38 ms)
/// ```
///
/// Bodies and headers are left out on purpose — they're noisy, and headers can
/// carry credentials. Added only when `AppConfig.enableNetworkLogging` is on.
class LoggingInterceptor extends Interceptor {
  LoggingInterceptor({void Function(String message)? log})
    : _log = log ?? ((message) => developer.log(message, name: 'api'));

  final void Function(String message) _log;

  static const _stopwatchKey = 'logging.stopwatch';

  @override
  void onRequest(RequestOptions options, RequestInterceptorHandler handler) {
    options.extra[_stopwatchKey] = Stopwatch()..start();
    _log('→ ${options.method} ${options.uri}');
    handler.next(options);
  }

  @override
  void onResponse(
    Response<dynamic> response,
    ResponseInterceptorHandler handler,
  ) {
    final options = response.requestOptions;
    _log(
      '← ${response.statusCode} ${options.method} ${options.uri}'
      '${_elapsed(options)}',
    );
    handler.next(response);
  }

  @override
  void onError(DioException err, ErrorInterceptorHandler handler) {
    final options = err.requestOptions;
    final status = err.response?.statusCode;
    _log(
      '✕ ${status ?? err.type.name} ${options.method} ${options.uri}'
      '${_elapsed(options)}',
    );
    handler.next(err);
  }

  static String _elapsed(RequestOptions options) {
    final stopwatch = options.extra[_stopwatchKey];
    return stopwatch is Stopwatch
        ? ' (${stopwatch.elapsedMilliseconds} ms)'
        : '';
  }
}
