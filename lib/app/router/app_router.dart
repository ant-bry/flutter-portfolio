import 'package:flutter/widgets.dart';
import 'package:go_router/go_router.dart';
import 'package:portfolio/app/router/not_found_page.dart';
import 'package:portfolio/features/navigation/presentation/cubit/navigation_cubit.dart';
import 'package:portfolio/features/portfolio/presentation/pages/home_page.dart';

/// Every path the app answers to. Use these (or the named routes) instead of
/// string literals: `context.go(AppRoutes.home)`.
abstract final class AppRoutes {
  static const home = '/';

  /// `/about`, `/work`, `/contact`, ... — opens the page scrolled to that
  /// section, so you can share a link straight to your projects.
  static const section = '/:section';

  static String forSection(PortfolioSection section) =>
      section == PortfolioSection.home ? home : '/${section.name}';
}

/// Route names, for `context.goNamed(...)`.
abstract final class RouteNames {
  static const home = 'home';
  static const section = 'section';
}

/// Builds the app's router. `PortfolioApp` creates one per app instance, so
/// each widget test starts from a clean navigation stack.
///
/// To add a screen (a blog, a project detail page, ...), add a [GoRoute] here
/// and a path in [AppRoutes]. Put routes with more than one segment
/// (`/projects/:slug`) above [AppRoutes.section] so it doesn't claim them first.
GoRouter createRouter({String initialLocation = AppRoutes.home}) {
  return GoRouter(
    initialLocation: initialLocation,
    routes: [
      GoRoute(
        path: AppRoutes.home,
        name: RouteNames.home,
        pageBuilder: (context, state) => _homePage(),
      ),
      GoRoute(
        path: AppRoutes.section,
        name: RouteNames.section,
        pageBuilder: (context, state) {
          final section = PortfolioSection.fromPath(
            state.pathParameters['section'],
          );
          if (section == null) {
            return NoTransitionPage(
              key: state.pageKey,
              child: NotFoundPage(location: state.uri.path),
            );
          }
          return _homePage(initialSection: section);
        },
      ),
    ],
    errorBuilder: (context, state) => NotFoundPage(location: state.uri.path),
  );
}

/// `/` and `/<section>` share one page key, so moving between them updates the
/// existing [HomePage] (which then scrolls) instead of pushing a new one.
const _homePageKey = ValueKey<String>('home-page');

Page<void> _homePage({PortfolioSection? initialSection}) => NoTransitionPage(
  key: _homePageKey,
  child: HomePage(initialSection: initialSection),
);
