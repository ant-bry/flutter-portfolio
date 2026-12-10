import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:portfolio/app/app.dart';
import 'package:portfolio/core/l10n/l10n.dart';
import 'package:portfolio/core/network/api_exception.dart';
import 'package:portfolio/features/navigation/presentation/cubit/navigation_cubit.dart';
import 'package:portfolio/features/navigation/presentation/portfolio_section_label.dart';
import 'package:portfolio/features/portfolio/data/repositories/static_portfolio_repository.dart';
import 'package:portfolio/features/portfolio/presentation/bloc/portfolio_bloc.dart';
import 'package:portfolio/features/portfolio/presentation/widgets/nav_bar.dart';

import '../helpers/helpers.dart';

void main() {
  final l10n = lookupAppLocalizations(const Locale('en'));

  testWidgets('shows a loader, then the page once content loads', (
    tester,
  ) async {
    tester.useDesktopSurface();

    await tester.pumpWidget(const PortfolioApp());
    expect(find.byType(CircularProgressIndicator), findsOneWidget);

    await tester.pumpAndSettle();

    final content = await const StaticPortfolioRepository().fetchContent();
    expect(find.byType(CircularProgressIndicator), findsNothing);
    expect(find.text(content.profile.role), findsWidgets);
    expect(find.text(l10n.navWork), findsWidgets);
  });

  testWidgets('surfaces a retry when loading fails', (tester) async {
    tester.useDesktopSurface();

    await tester.pumpWidget(
      const PortfolioApp(repository: FailingPortfolioRepository()),
    );
    await tester.pumpAndSettle();

    expect(find.text(l10n.loadFailedMessage), findsOneWidget);
    expect(find.text(l10n.retryButton), findsOneWidget);
    expect(find.byType(NavBar), findsNothing);
  });

  testWidgets('tells the visitor when the API is unreachable', (tester) async {
    tester.useDesktopSurface();

    await tester.pumpWidget(
      const PortfolioApp(
        repository: FailingPortfolioRepository(
          NoConnectionException('refused'),
        ),
      ),
    );
    await tester.pumpAndSettle();

    expect(find.text(l10n.loadFailedOffline), findsOneWidget);
  });

  testWidgets('a failed refresh keeps the page and offers a retry', (
    tester,
  ) async {
    tester.useDesktopSurface();
    final content = await const StaticPortfolioRepository().fetchContent();
    final repository = ScriptedPortfolioRepository([
      () async => content,
      () async => throw const ServerErrorException(503, 'restarting'),
      () async => content,
    ]);

    await tester.pumpWidget(PortfolioApp(repository: repository));
    await tester.pumpAndSettle();

    tester
        .element(find.byType(NavBar))
        .read<PortfolioBloc>()
        .add(const PortfolioRequested());
    await tester.pumpAndSettle();

    // Still on the page, with a snackbar rather than the error view.
    expect(find.byType(NavBar), findsOneWidget);
    expect(find.text(l10n.loadFailedServer), findsNothing);
    expect(find.text(l10n.refreshFailed), findsOneWidget);

    await tester.tap(find.widgetWithText(SnackBarAction, l10n.retryButton));
    await tester.pumpAndSettle();
    expect(repository.calls, 3);
  });

  testWidgets('pull to refresh reloads the content', (tester) async {
    final content = await const StaticPortfolioRepository().fetchContent();
    final repository = ScriptedPortfolioRepository([
      () async => content,
      () async => content,
    ]);

    await tester.pumpWidget(PortfolioApp(repository: repository));
    await tester.pumpAndSettle();
    expect(repository.calls, 1);

    await tester.fling(
      find.byType(SingleChildScrollView),
      const Offset(0, 400),
      1000,
    );
    await tester.pumpAndSettle();

    expect(repository.calls, 2);
    expect(find.byType(RefreshProgressIndicator), findsNothing);
  });

  testWidgets('theme toggle switches brightness', (tester) async {
    tester.useDesktopSurface();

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
    tester.useDesktopSurface();

    await tester.pumpWidget(const PortfolioApp());
    await tester.pumpAndSettle();

    final scrollView = tester.widget<SingleChildScrollView>(
      find.byType(SingleChildScrollView),
    );
    expect(scrollView.controller!.offset, 0);

    await tester.tap(
      find.descendant(
        of: find.byType(NavBar),
        matching: find.text(PortfolioSection.work.label(l10n)),
      ),
    );
    await tester.pumpAndSettle();

    expect(scrollView.controller!.offset, greaterThan(0));

    final navigation = tester
        .element(find.byType(NavBar))
        .read<NavigationCubit>();
    expect(navigation.state.activeSection, PortfolioSection.work);
    expect(navigation.state.scrollRequest, isNull);
  });
}
