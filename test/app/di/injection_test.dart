import 'package:dio/dio.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:portfolio/app/di/injection.dart';
import 'package:portfolio/core/config/app_config.dart';
import 'package:portfolio/core/network/api_client.dart';
import 'package:portfolio/core/network/interceptors/logging_interceptor.dart';
import 'package:portfolio/core/network/interceptors/retry_interceptor.dart';
import 'package:portfolio/features/portfolio/data/repositories/api_portfolio_repository.dart';
import 'package:portfolio/features/portfolio/data/repositories/static_portfolio_repository.dart';
import 'package:portfolio/features/portfolio/domain/repositories/portfolio_repository.dart';

void main() {
  group('configureDependencies', () {
    tearDown(resetDependencies);

    test('registers the config it was given', () async {
      await configureDependencies(AppConfig.production);

      expect(getIt<AppConfig>(), same(AppConfig.production));
    });

    test('backs PortfolioRepository with the API by default', () async {
      await configureDependencies(AppConfig.development);

      final repository = getIt<PortfolioRepository>();
      expect(repository, isA<ApiPortfolioRepository>());
      // Lazy singleton: the same instance every time.
      expect(getIt<PortfolioRepository>(), same(repository));

      final dio = getIt<Dio>();
      expect(
        dio.options.baseUrl,
        resolveApiBaseUrl(AppConfig.development.apiBaseUrl),
      );
      expect(dio.interceptors.whereType<RetryInterceptor>(), hasLength(1));
      expect(dio.interceptors.whereType<LoggingInterceptor>(), hasLength(1));
    });

    test('keeps network logging out of production', () async {
      await configureDependencies(AppConfig.production);

      expect(
        getIt<Dio>().interceptors.whereType<LoggingInterceptor>(),
        isEmpty,
      );
    });

    test('uses the bundled content when asked to', () async {
      const config = AppConfig(
        environment: Environment.development,
        appName: 'Offline',
        apiBaseUrl: 'http://localhost:3000',
        contentSource: ContentSource.bundled,
        enableBlocLogging: false,
        enableNetworkLogging: false,
        enableCrashReporting: false,
        enableAnalytics: false,
        showEnvironmentBadge: false,
        simulatedLoadDelay: Duration(milliseconds: 5),
      );
      await configureDependencies(config);

      final repository = getIt<PortfolioRepository>();
      expect(repository, isA<StaticPortfolioRepository>());
      expect(
        (repository as StaticPortfolioRepository).delay,
        const Duration(milliseconds: 5),
      );
      // No HTTP client when nothing needs one.
      expect(getIt.isRegistered<Dio>(), isFalse);
    });
  });
}
