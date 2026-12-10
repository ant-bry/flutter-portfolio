import 'dart:async';
import 'dart:convert';
import 'dart:io';
import 'dart:typed_data';

import 'package:dio/dio.dart';

/// Produces the response — or throws the failure — for one request.
typedef FakeReply = FutureOr<ResponseBody> Function(RequestOptions options);

/// Stands in for the network under Dio: answers each request with the next
/// queued [FakeReply] and records what was asked for.
class FakeHttpAdapter implements HttpClientAdapter {
  FakeHttpAdapter([Iterable<FakeReply> replies = const []])
    : _replies = [...replies];

  final List<FakeReply> _replies;

  /// Every request that reached the "network", in order (retries included).
  final List<RequestOptions> requests = [];

  @override
  Future<ResponseBody> fetch(
    RequestOptions options,
    Stream<Uint8List>? requestStream,
    Future<void>? cancelFuture,
  ) async {
    requests.add(options);
    if (_replies.isEmpty) {
      throw StateError('No reply queued for ${options.method} ${options.uri}');
    }
    return _replies.removeAt(0)(options);
  }

  @override
  void close({bool force = false}) {}
}

/// A JSON response, the way the API sends one.
FakeReply jsonReply(Object? body, {int status = 200}) =>
    (_) => ResponseBody.fromString(
      jsonEncode(body),
      status,
      headers: {
        Headers.contentTypeHeader: [Headers.jsonContentType],
      },
    );

/// A non-JSON response, e.g. an HTML page from the wrong host.
FakeReply textReply(String body, {String contentType = 'text/html'}) =>
    (_) => ResponseBody.fromString(
      body,
      200,
      headers: {
        Headers.contentTypeHeader: [contentType],
      },
    );

/// The API's error body: {"error": {"code": …, "message": …}}.
FakeReply errorReply(int status, {String code = 'ERROR', String? message}) =>
    jsonReply({
      'error': {'code': code, 'message': message ?? 'HTTP $status'},
    }, status: status);

/// Nothing listening on the port / no network.
FakeReply connectionRefused() =>
    (options) => throw DioException.connectionError(
      requestOptions: options,
      reason: 'Connection refused',
    );

/// The server accepted the connection but never answered.
FakeReply receiveTimeout() =>
    (options) => throw DioException.receiveTimeout(
      timeout: const Duration(seconds: 15),
      requestOptions: options,
    );

/// The real `GET /api/portfolio` body, captured from portfolio-backend.
Map<String, dynamic> portfolioFixture() =>
    jsonDecode(File('test/fixtures/portfolio_response.json').readAsStringSync())
        as Map<String, dynamic>;
