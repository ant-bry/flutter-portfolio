import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:portfolio/app/app.dart';
import 'package:portfolio/app/router/app_router.dart';
import 'package:portfolio/app/router/not_found_page.dart';
import 'package:portfolio/core/l10n/l10n.dart';
import 'package:portfolio/features/navigation/presentation/cubit/navigation_cubit.dart';
import 'package:portfolio/features/portfolio/presentation/pages/home_page.dart';
import 'package:portfolio/features/portfolio/presentation/widgets/nav_bar.dart';

import '../../helpers/helpers.dart';

void main() {
  final l10n = lookupAppLocalizations(const Locale('en'));

  double scrollOffset(WidgetTester tester) => tester
      .widget<SingleChildScrollView>(find.byType(SingleChildScrollView))
      .controller!
      .offset;

  group('AppRoutes', () {
    test('maps sections to paths and back', () {
      expect(AppRoutes.forSection(PortfolioSection.home), '/');
      expect(AppRoutes.forSection(PortfolioSection.work), '/work');
      for (final section in PortfolioSection.values) {
        expect(PortfolioSection.fromPath(section.name), section);
      }
      expect(PortfolioSection.fromPath('nope'), isNull);
      expect(PortfolioSection.fromPath(null), isNull);
    });
  });

  group('router', () {
    testWidgets('/ opens the home page at the top', (tester) async {
      tester.useDesktopSurface();

      await tester.pumpWidget(const PortfolioApp());
      await tester.pumpAndSettle();

      expect(find.byType(HomePage), findsOneWidget);
      expect(scrollOffset(tester), 0);
    });

    testWidgets('a section deep link scrolls there once content loads', (
      tester,
    ) async {
      tester.useDesktopSurface();

      await tester.pumpWidget(
        PortfolioApp(
          initialLocation: AppRoutes.forSection(PortfolioSection.work),
        ),
      );
      await tester.pumpAndSettle();

      expect(find.byType(HomePage), findsOneWidget);
      expect(scrollOffset(tester), greaterThan(0));
      final navigation = tester
          .element(find.byType(NavBar))
          .read<NavigationCubit>();
      expect(navigation.state.activeSection, PortfolioSection.work);
    });

    testWidgets('an unknown section shows the not-found page', (tester) async {
      tester.useDesktopSurface();

      await tester.pumpWidget(const PortfolioApp(initialLocation: '/blog'));
      await tester.pumpAndSettle();

      expect(find.byType(NotFoundPage), findsOneWidget);
      expect(find.text(l10n.notFoundMessage('/blog')), findsOneWidget);
    });

    testWidgets('an unmatched nested path shows the not-found page', (
      tester,
    ) async {
      tester.useDesktopSurface();

      await tester.pumpWidget(const PortfolioApp(initialLocation: '/a/b'));
      await tester.pumpAndSettle();

      expect(find.byType(NotFoundPage), findsOneWidget);
    });

    testWidgets('"back to home" leaves the not-found page', (tester) async {
      tester.useDesktopSurface();

      await tester.pumpWidget(const PortfolioApp(initialLocation: '/blog'));
      await tester.pumpAndSettle();

      await tester.tap(find.text(l10n.notFoundBackHome));
      await tester.pumpAndSettle();

      expect(find.byType(NotFoundPage), findsNothing);
      expect(find.byType(HomePage), findsOneWidget);
    });
  });
}
