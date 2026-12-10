import 'package:flutter_test/flutter_test.dart';
import 'package:portfolio/app/app.dart';
import 'package:portfolio/core/config/app_config.dart';
import 'package:portfolio/core/widgets/environment_badge.dart';

import '../../helpers/helpers.dart';

void main() {
  group('AppConfig', () {
    test('development is loud and local', () {
      const config = AppConfig.development;

      expect(config.isDevelopment, isTrue);
      expect(config.isProduction, isFalse);
      expect(config.enableBlocLogging, isTrue);
      expect(config.showEnvironmentBadge, isTrue);
      expect(config.enableCrashReporting, isFalse);
      expect(config.enableAnalytics, isFalse);
    });

    test('production is quiet and reports', () {
      const config = AppConfig.production;

      expect(config.isProduction, isTrue);
      expect(config.enableBlocLogging, isFalse);
      expect(config.showEnvironmentBadge, isFalse);
      expect(config.enableCrashReporting, isTrue);
      expect(config.simulatedLoadDelay, Duration.zero);
    });

    test('both environments read content from the API by default', () {
      // The suite runs without -DBUNDLED_CONTENT / -DAPI_BASE_URL.
      expect(AppConfig.development.contentSource, ContentSource.api);
      expect(AppConfig.production.contentSource, ContentSource.api);
      expect(AppConfig.development.apiBaseUrl, 'http://localhost:3000');
      expect(AppConfig.development.enableNetworkLogging, isTrue);
      expect(AppConfig.production.enableNetworkLogging, isFalse);
      expect(AppConfig.production.apiBaseUrl, startsWith('https://'));
    });

    test('falls back to development without a --dart-define', () {
      // The suite runs without -DENV, so this exercises the default path.
      expect(AppConfig.fromDartDefine(), same(AppConfig.development));
    });
  });

  group('environment badge', () {
    testWidgets('shows in development', (tester) async {
      tester.useDesktopSurface();

      await tester.pumpWidget(
        const PortfolioApp(config: AppConfig.development),
      );
      await tester.pumpAndSettle();

      expect(find.byType(EnvironmentBadge), findsOneWidget);
      expect(find.textContaining('DEV'), findsOneWidget);
    });

    testWidgets('is absent in production', (tester) async {
      tester.useDesktopSurface();

      await tester.pumpWidget(const PortfolioApp(config: AppConfig.production));
      await tester.pumpAndSettle();

      expect(find.byType(EnvironmentBadge), findsNothing);
    });
  });
}
