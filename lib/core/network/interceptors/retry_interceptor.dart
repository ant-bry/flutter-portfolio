import 'package:dio/dio.dart';

/// Retries requests that failed for reasons that tend to fix themselves — a
/// dropped connection, a timeout, or a 502/503/504 from a proxy while the API
/// restarts — waiting a little longer before each attempt.
///
/// Only idempotent methods (GET, HEAD) are retried, so a write is never sent
/// twice. Client errors (4xx) aren't retried: asking again won't change the
/// answer.
class RetryInterceptor extends Interceptor {
  RetryInterceptor({required this.dio, this.delays = defaultDelays});

  /// The client to re-send failed requests through.
  final Dio dio;

  /// Two retries: after 400 ms, then after another 1.2 s.
  static const defaultDelays = [
    Duration(milliseconds: 400),
    Duration(milliseconds: 1200),
  ];

  /// How long to wait before each retry. Its length is the retry budget.
  final List<Duration> delays;

  static const _attemptKey = 'retry.attempt';
  static const _retryableMethods = {'GET', 'HEAD'};
  static const _retryableStatuses = {502, 503, 504};

  /// Whether [exception] is worth another attempt.
  static bool shouldRetry(DioException exception) {
    final method = exception.requestOptions.method.toUpperCase();
    if (!_retryableMethods.contains(method)) return false;

    return switch (exception.type) {
      DioExceptionType.connectionTimeout ||
      DioExceptionType.receiveTimeout ||
      DioExceptionType.connectionError => true,
      DioExceptionType.badResponse => _retryableStatuses.contains(
        exception.response?.statusCode,
      ),
      _ => false,
    };
  }

  @override
  Future<void> onError(
    DioException err,
    ErrorInterceptorHandler handler,
  ) async {
    final options = err.requestOptions;
    final attempt = options.extra[_attemptKey] as int? ?? 0;

    if (attempt >= delays.length ||
        !shouldRetry(err) ||
        _isCancelled(options)) {
      return handler.next(err);
    }

    await Future<void>.delayed(delays[attempt]);
    if (_isCancelled(options)) return handler.next(err);

    options.extra[_attemptKey] = attempt + 1;
    try {
      // Goes through every interceptor again, including this one, which
      // handles the next retry if this attempt fails too.
      handler.resolve(await dio.fetch<dynamic>(options));
    } on DioException catch (retryError) {
      handler.next(retryError);
    }
  }

  static bool _isCancelled(RequestOptions options) =>
      options.cancelToken?.isCancelled ?? false;
}
