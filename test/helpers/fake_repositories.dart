import 'package:portfolio/core/network/api_exception.dart';
import 'package:portfolio/features/portfolio/domain/entities/entities.dart';
import 'package:portfolio/features/portfolio/domain/repositories/portfolio_repository.dart';

/// Returns whatever content you hand it — no config file involved.
class FakePortfolioRepository implements PortfolioRepository {
  const FakePortfolioRepository(this.content);

  final PortfolioContent content;

  @override
  Future<PortfolioContent> fetchContent() async => content;
}

/// Always fails with [error], for exercising the error + retry path.
class FailingPortfolioRepository implements PortfolioRepository {
  const FailingPortfolioRepository([
    this.error = const UnknownApiException('no network'),
  ]);

  final Object error;

  @override
  Future<PortfolioContent> fetchContent() async => throw error;
}

/// Answers each call with the next scripted result and counts the calls —
/// for refresh and concurrency scenarios.
class ScriptedPortfolioRepository implements PortfolioRepository {
  ScriptedPortfolioRepository(List<Future<PortfolioContent> Function()> script)
    : _script = [...script];

  final List<Future<PortfolioContent> Function()> _script;

  int calls = 0;

  @override
  Future<PortfolioContent> fetchContent() {
    calls++;
    if (_script.isEmpty) throw StateError('fetchContent called $calls times');
    return _script.removeAt(0)();
  }
}
