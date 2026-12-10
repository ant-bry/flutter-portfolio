import 'package:dio/dio.dart';
import 'package:flutter/foundation.dart';

import 'package:portfolio/core/network/interceptors/logging_interceptor.dart';
import 'package:portfolio/core/network/interceptors/retry_interceptor.dart';

/// Paths on the content API (portfolio-backend), relative to the base URL.
abstract final class ApiEndpoints {
  /// Everything the site renders, in one response.
  static const portfolio = '/api/portfolio';
}

/// Builds the one [Dio] instance every remote data source shares.
///
/// * JSON in and out, with connect and receive timeouts.
/// * [RetryInterceptor]: transient failures on GETs are retried with backoff.
/// * [LoggingInterceptor] when [enableLogging] is on (development).
///
/// [httpClientAdapter] and [retryDelays] are there for tests: a fake adapter
/// stands in for the network, and zero delays keep retries instant.
Dio createApiClient({
  required String baseUrl,
  bool enableLogging = false,
  List<Duration> retryDelays = RetryInterceptor.defaultDelays,
  HttpClientAdapter? httpClientAdapter,
}) {
  final dio = Dio(
    BaseOptions(
      baseUrl: resolveApiBaseUrl(baseUrl),
      connectTimeout: const Duration(seconds: 10),
      receiveTimeout: const Duration(seconds: 15),
      responseType: ResponseType.json,
      // `Accept` is a CORS-safelisted header, so browsers send GETs without a
      // preflight request.
      headers: {Headers.acceptHeader: Headers.jsonContentType},
    ),
  );

  if (httpClientAdapter != null) dio.httpClientAdapter = httpClientAdapter;

  // Logging first, so every retry attempt is logged too.
  if (enableLogging) dio.interceptors.add(LoggingInterceptor());
  dio.interceptors.add(RetryInterceptor(dio: dio, delays: retryDelays));

  return dio;
}

/// The Android emulator's `localhost` is the emulator itself. The machine
/// running the API (`npm run dev`) is reachable at 10.0.2.2, so a localhost
/// URL is rewritten there. Every other URL and platform is left alone.
String resolveApiBaseUrl(
  String baseUrl, {
  TargetPlatform? platform,
  bool isWeb = kIsWeb,
}) {
  final uri = Uri.tryParse(baseUrl);
  final isAndroid =
      (platform ?? defaultTargetPlatform) == TargetPlatform.android;
  if (uri == null || isWeb || !isAndroid) return baseUrl;
  if (uri.host != 'localhost' && uri.host != '127.0.0.1') return baseUrl;
  return uri.replace(host: '10.0.2.2').toString();
}
