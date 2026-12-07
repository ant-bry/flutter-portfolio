import 'package:portfolio/data/portfolio_repository.dart';
import 'package:portfolio/models/models.dart';

/// Returns whatever content you hand it — no config file involved.
class FakePortfolioRepository implements PortfolioRepository {
  const FakePortfolioRepository(this.content);

  final PortfolioContent content;

  @override
  Future<PortfolioContent> fetchContent() async => content;
}

/// Always fails, for exercising the error + retry path.
class FailingPortfolioRepository implements PortfolioRepository {
  const FailingPortfolioRepository();

  @override
  Future<PortfolioContent> fetchContent() async =>
      throw Exception('no network');
}
