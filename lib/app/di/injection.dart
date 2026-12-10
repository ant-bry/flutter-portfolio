import 'package:dio/dio.dart';
import 'package:get_it/get_it.dart';
import 'package:portfolio/core/config/app_config.dart';
import 'package:portfolio/core/network/api_client.dart';
import 'package:portfolio/features/portfolio/data/repositories/api_portfolio_repository.dart';
import 'package:portfolio/features/portfolio/data/repositories/static_portfolio_repository.dart';
import 'package:portfolio/features/portfolio/data/sources/portfolio_remote_data_source.dart';
import 'package:portfolio/features/portfolio/domain/repositories/portfolio_repository.dart';

/// The app-wide service locator.
final GetIt getIt = GetIt.instance;

/// Registers every service and repository the app needs. Called once from
/// `bootstrap()`, before `runApp`.
///
/// This is the composition root: the one place that decides *which*
/// implementation backs each interface. [AppConfig.contentSource] chooses
/// between the API and the bundled content.
///
/// Widgets don't call `getIt` themselves. `bootstrap()` hands what they need to
/// `PortfolioApp`, which exposes it through `RepositoryProvider`, so widget
/// tests can still inject fakes through the constructor without touching the
/// locator. Use `getIt` directly from plain Dart code (API clients, services)
/// that has no `BuildContext`.
Future<void> configureDependencies(AppConfig config) async {
  getIt.registerSingleton<AppConfig>(config);

  switch (config.contentSource) {
    case ContentSource.api:
      getIt
        // Network ────────────────────────────────────────────────────────
        ..registerLazySingleton<Dio>(
          () => createApiClient(
            baseUrl: config.apiBaseUrl,
            enableLogging: config.enableNetworkLogging,
          ),
          dispose: (dio) => dio.close(),
        )
        // Data sources ───────────────────────────────────────────────────
        ..registerLazySingleton<PortfolioRemoteDataSource>(
          () => PortfolioRemoteDataSource(getIt<Dio>()),
        )
        // Repositories ───────────────────────────────────────────────────
        ..registerLazySingleton<PortfolioRepository>(
          () => ApiPortfolioRepository(
            remote: getIt<PortfolioRemoteDataSource>(),
          ),
        );

    case ContentSource.bundled:
      getIt.registerLazySingleton<PortfolioRepository>(
        () => StaticPortfolioRepository(delay: config.simulatedLoadDelay),
      );
  }

  // Services that need async setup (shared preferences, a database, ...)
  // go here with `registerSingletonAsync`, then `await getIt.allReady();`.
}

/// Clears every registration — call it in a test's `tearDown`.
Future<void> resetDependencies() => getIt.reset();
