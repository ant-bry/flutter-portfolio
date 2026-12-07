import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:portfolio/app.dart';
import 'package:portfolio/blocs/navigation/navigation_cubit.dart';
import 'package:portfolio/data/portfolio_repository.dart';
import 'package:portfolio/widgets/nav_bar.dart';

import 'helpers/fake_repositories.dart';

void main() {
  /// A desktop-sized surface so the wide layout branch is exercised.
  void useDesktopSurface(WidgetTester tester) {
    tester.view.physicalSize = const Size(1440, 2400);
    tester.view.devicePixelRatio = 1.0;
    addTearDown(tester.view.reset);
  }

  testWidgets('shows a loader, then the page once content loads', (
    tester,
  ) async {
    useDesktopSurface(tester);

    await tester.pumpWidget(const PortfolioApp());
    expect(find.byType(CircularProgressIndicator), findsOneWidget);

    await tester.pumpAndSettle();

    final content = await const StaticPortfolioRepository().fetchContent();
    expect(find.byType(CircularProgressIndicator), findsNothing);
    expect(find.text(content.profile.role), findsWidgets);
    expect(find.text('Work'), findsWidgets);
  });

  testWidgets('surfaces a retry when loading fails', (tester) async {
    useDesktopSurface(tester);

    await tester.pumpWidget(
      const PortfolioApp(repository: FailingPortfolioRepository()),
    );
    await tester.pumpAndSettle();

    expect(find.text('Try again'), findsOneWidget);
    expect(find.byType(NavBar), findsNothing);
  });

  testWidgets('theme toggle switches brightness', (tester) async {
    useDesktopSurface(tester);

    await tester.pumpWidget(const PortfolioApp());
    await tester.pumpAndSettle();

    Brightness brightness() =>
        Theme.of(tester.element(find.byType(NavBar))).brightness;

    final before = brightness();
    await tester.tap(
      find.byIcon(
        before == Brightness.dark
            ? Icons.light_mode_outlined
            : Icons.dark_mode_outlined,
      ),
    );
    await tester.pumpAndSettle();

    expect(brightness(), isNot(before));
  });

  testWidgets('tapping a nav link scrolls to that section', (tester) async {
    useDesktopSurface(tester);

    await tester.pumpWidget(const PortfolioApp());
    await tester.pumpAndSettle();

    final scrollView = tester.widget<SingleChildScrollView>(
      find.byType(SingleChildScrollView),
    );
    expect(scrollView.controller!.offset, 0);

    await tester.tap(find.text(PortfolioSection.work.label));
    await tester.pumpAndSettle();

    expect(scrollView.controller!.offset, greaterThan(0));

    final navigation = tester
        .element(find.byType(NavBar))
        .read<NavigationCubit>();
    expect(navigation.state.activeSection, PortfolioSection.work);
    expect(navigation.state.scrollRequest, isNull);
  });
}
