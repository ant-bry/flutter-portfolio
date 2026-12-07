import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:portfolio/app.dart';
import 'package:portfolio/config/app_config.dart';
import 'package:portfolio/widgets/environment_badge.dart';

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

    test('falls back to development without a --dart-define', () {
      // The suite runs without -DENV, so this exercises the default path.
      expect(AppConfig.fromDartDefine(), same(AppConfig.development));
    });
  });

  group('environment badge', () {
    void useDesktopSurface(WidgetTester tester) {
      tester.view.physicalSize = const Size(1440, 2400);
      tester.view.devicePixelRatio = 1.0;
      addTearDown(tester.view.reset);
    }

    testWidgets('shows in development', (tester) async {
      useDesktopSurface(tester);

      await tester.pumpWidget(
        const PortfolioApp(config: AppConfig.development),
      );
      await tester.pumpAndSettle();

      expect(find.byType(EnvironmentBadge), findsOneWidget);
      expect(find.textContaining('DEV'), findsOneWidget);
    });

    testWidgets('is absent in production', (tester) async {
      useDesktopSurface(tester);

      await tester.pumpWidget(const PortfolioApp(config: AppConfig.production));
      await tester.pumpAndSettle();

      expect(find.byType(EnvironmentBadge), findsNothing);
    });
  });
}
