import 'package:dio/dio.dart';

import 'package:portfolio/core/network/api_client.dart';
import 'package:portfolio/core/network/api_exception.dart';
import 'package:portfolio/features/portfolio/data/models/portfolio_content_model.dart';

/// Talks to the portfolio-backend API. Returns API-shaped models; mapping them
/// to domain entities is the repository's job.
///
/// Every method throws an [ApiException] on failure, never a [DioException].
class PortfolioRemoteDataSource {
  const PortfolioRemoteDataSource(this._dio);

  final Dio _dio;

  /// `GET /api/portfolio` — everything the site renders, in one request.
  Future<PortfolioContentModel> fetchPortfolio() {
    return guardApiCall(() async {
      final response = await _dio.get<Object?>(ApiEndpoints.portfolio);
      final body = response.data;
      if (body is! Map<String, dynamic>) {
        // e.g. an HTML page because API_BASE_URL points at the wrong host.
        throw InvalidResponseException(
          'Expected a JSON object from ${response.realUri}, '
          'got ${body.runtimeType}',
        );
      }
      return PortfolioContentModel.fromJson(body);
    });
  }
}
