import 'package:dio/dio.dart';
import 'package:equatable/equatable.dart';

/// Why a call to the content API failed, in terms the app can act on.
///
/// Data sources translate every [DioException] — and every response that isn't
/// the shape they expect — into one of these, so nothing above the data layer
/// depends on Dio. The UI picks a message by type:
///
/// ```dart
/// switch (error) {
///   NoConnectionException() => 'Check your connection',
///   ServerErrorException() => 'The server had a problem',
///   _ => 'Something went wrong',
/// }
/// ```
sealed class ApiException extends Equatable implements Exception {
  const ApiException(this.message);

  /// Maps Dio's failure types onto the app's.
  factory ApiException.fromDioException(DioException exception) {
    return switch (exception.type) {
      DioExceptionType.connectionTimeout ||
      DioExceptionType.sendTimeout ||
      DioExceptionType.receiveTimeout ||
      DioExceptionType.transformTimeout => RequestTimeoutException(
        '${exception.requestOptions.uri} timed out',
      ),
      DioExceptionType.connectionError ||
      DioExceptionType.badCertificate => NoConnectionException(
        'Could not reach ${exception.requestOptions.uri}: '
        '${exception.error ?? exception.message}',
      ),
      DioExceptionType.badResponse => _fromResponse(exception),
      DioExceptionType.cancel => const RequestCancelledException(),
      DioExceptionType.unknown => UnknownApiException(
        '${exception.error ?? exception.message}',
      ),
    };
  }

  static ApiException _fromResponse(DioException exception) {
    final response = exception.response;
    final status = response?.statusCode ?? 0;

    // The API's error body: {"error": {"code": "...", "message": "..."}}.
    final body = response?.data;
    final error = body is Map ? body['error'] : null;
    final code = error is Map ? error['code'] as String? : null;
    final message = error is Map ? error['message'] as String? : null;

    final detail =
        '${exception.requestOptions.method} '
        '${exception.requestOptions.uri} → $status'
        '${message == null ? '' : ': $message'}';

    if (status >= 500) return ServerErrorException(status, detail);
    if (status >= 400) return ClientErrorException(status, detail, code: code);
    return UnknownApiException(detail);
  }

  /// Developer-facing detail for logs. Never shown to visitors.
  final String message;

  @override
  List<Object?> get props => [message];

  @override
  String toString() => '$runtimeType: $message';
}

/// No connection, DNS failure, refused connection or an untrusted certificate.
final class NoConnectionException extends ApiException {
  const NoConnectionException(super.message);
}

/// The server didn't answer in time.
final class RequestTimeoutException extends ApiException {
  const RequestTimeoutException(super.message);
}

/// A 5xx — the server is down, restarting or broken. Usually temporary.
final class ServerErrorException extends ApiException {
  const ServerErrorException(this.statusCode, String message) : super(message);

  final int statusCode;

  @override
  List<Object?> get props => [statusCode, message];
}

/// A 4xx — the request itself was refused (not found, unauthorised, …).
final class ClientErrorException extends ApiException {
  const ClientErrorException(this.statusCode, String message, {this.code})
    : super(message);

  final int statusCode;

  /// The API's machine-readable error code, e.g. `NOT_FOUND`.
  final String? code;

  @override
  List<Object?> get props => [statusCode, code, message];
}

/// The server answered, but not with the data the app expects — usually a
/// wrong base URL or an API version mismatch.
final class InvalidResponseException extends ApiException {
  const InvalidResponseException(super.message);
}

/// The request was cancelled through its `CancelToken`.
final class RequestCancelledException extends ApiException {
  const RequestCancelledException() : super('Request cancelled');
}

/// Anything else.
final class UnknownApiException extends ApiException {
  const UnknownApiException(super.message);
}

/// Runs [call] and rethrows whatever it throws as an [ApiException], so every
/// data source reports failures the same way.
Future<T> guardApiCall<T>(Future<T> Function() call) async {
  try {
    return await call();
  } on ApiException {
    rethrow;
  } on DioException catch (exception) {
    throw ApiException.fromDioException(exception);
  } on FormatException catch (exception) {
    // Thrown by the JSON readers when a field is missing or mistyped.
    throw InvalidResponseException('Malformed response: ${exception.message}');
  }
}
