import 'package:portfolio/core/network/api_exception.dart';
import 'package:portfolio/features/portfolio/data/sources/portfolio_remote_data_source.dart';
import 'package:portfolio/features/portfolio/domain/entities/entities.dart';
import 'package:portfolio/features/portfolio/domain/repositories/portfolio_repository.dart';

/// Loads the site's content from the portfolio-backend API.
///
/// Registered by `configureDependencies` whenever
/// `AppConfig.contentSource` is `ContentSource.api` (the default).
class ApiPortfolioRepository implements PortfolioRepository {
  const ApiPortfolioRepository({required this.remote});

  final PortfolioRemoteDataSource remote;

  @override
  Future<PortfolioContent> fetchContent() async {
    final model = await remote.fetchPortfolio();
    try {
      return model.toEntity();
    } on FormatException catch (exception) {
      throw InvalidResponseException(exception.message);
    }
  }
}
