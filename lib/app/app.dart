import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';
import 'package:portfolio/app/router/app_router.dart';
import 'package:portfolio/core/config/app_config.dart';
import 'package:portfolio/core/l10n/l10n.dart';
import 'package:portfolio/core/theme/app_theme.dart';
import 'package:portfolio/core/widgets/environment_badge.dart';
import 'package:portfolio/features/navigation/presentation/cubit/navigation_cubit.dart';
import 'package:portfolio/features/portfolio/data/repositories/static_portfolio_repository.dart';
import 'package:portfolio/features/portfolio/domain/repositories/portfolio_repository.dart';
import 'package:portfolio/features/portfolio/presentation/bloc/portfolio_bloc.dart';
import 'package:portfolio/features/theme/presentation/cubit/theme_cubit.dart';

/// The root widget. Provides the environment config, the repository and the
/// three blocs the site runs on, then hands off to the router:
///
/// * [PortfolioBloc] — loads the content (events, because loading can fail and
///   is worth an audit trail).
/// * [ThemeCubit] — light / dark / system.
/// * [NavigationCubit] — active section, scroll state, scroll requests.
///
/// In the running app, `bootstrap()` resolves [config] and [repository] from
/// the service locator and passes them in. Tests construct this directly and
/// pass fakes, with no locator involved.
class PortfolioApp extends StatefulWidget {
  const PortfolioApp({
    super.key,
    this.config = AppConfig.development,
    this.repository = const StaticPortfolioRepository(),
    this.initialLocation = AppRoutes.home,
  });

  /// What differs per environment. Defaults to development so tests and
  /// `PortfolioApp()` in isolation still work.
  final AppConfig config;

  /// Where content comes from. `bootstrap()` passes the API-backed repository;
  /// the bundled default keeps tests and isolated runs network-free.
  final PortfolioRepository repository;

  /// Where the router starts when the platform doesn't supply a URL (tests,
  /// mobile). On the web, the browser's address bar wins.
  final String initialLocation;

  @override
  State<PortfolioApp> createState() => _PortfolioAppState();
}

class _PortfolioAppState extends State<PortfolioApp> {
  late final GoRouter _router = createRouter(
    initialLocation: widget.initialLocation,
  );

  @override
  void dispose() {
    _router.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return MultiRepositoryProvider(
      providers: [
        RepositoryProvider<AppConfig>.value(value: widget.config),
        RepositoryProvider<PortfolioRepository>.value(value: widget.repository),
      ],
      child: MultiBlocProvider(
        providers: [
          BlocProvider(create: (_) => ThemeCubit()),
          BlocProvider(create: (_) => NavigationCubit()),
          BlocProvider(
            create: (context) =>
                PortfolioBloc(repository: context.read<PortfolioRepository>())
                  ..add(const PortfolioRequested()),
          ),
        ],
        child: _AppView(router: _router),
      ),
    );
  }
}

class _AppView extends StatelessWidget {
  const _AppView({required this.router});

  final GoRouter router;

  @override
  Widget build(BuildContext context) {
    final config = context.read<AppConfig>();
    final themeMode = context.watch<ThemeCubit>().state;
    final profile = context.select(
      (PortfolioBloc bloc) => bloc.state.content?.profile,
    );

    final title = profile == null
        ? config.appName
        : '${profile.name} — ${profile.role}';

    return MaterialApp.router(
      title: config.isDevelopment ? '[DEV] $title' : title,
      debugShowCheckedModeBanner: false,
      themeMode: themeMode,
      theme: AppTheme.light(),
      darkTheme: AppTheme.dark(),
      localizationsDelegates: AppLocalizations.localizationsDelegates,
      supportedLocales: AppLocalizations.supportedLocales,
      routerConfig: router,
      builder: (context, child) {
        // Keep the layout readable if the user has a large text scale set.
        final media = MediaQuery.of(context);
        return MediaQuery(
          data: media.copyWith(
            textScaler: media.textScaler.clamp(
              minScaleFactor: 0.9,
              maxScaleFactor: 1.3,
            ),
          ),
          child: config.showEnvironmentBadge
              ? Stack(
                  children: [
                    child!,
                    EnvironmentBadge(config: config),
                  ],
                )
              : child!,
        );
      },
    );
  }
}
