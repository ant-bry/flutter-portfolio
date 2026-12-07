import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import 'blocs/navigation/navigation_cubit.dart';
import 'blocs/portfolio/portfolio_bloc.dart';
import 'blocs/theme/theme_cubit.dart';
import 'config/app_config.dart';
import 'data/portfolio_repository.dart';
import 'pages/home_page.dart';
import 'theme/app_theme.dart';
import 'widgets/environment_badge.dart';

/// Wires up the environment config, the repository and the three blocs the
/// site runs on:
///
/// * [PortfolioBloc] — loads the content (events, because loading can fail and
///   is worth an audit trail).
/// * [ThemeCubit] — light / dark / system.
/// * [NavigationCubit] — active section, scroll state, scroll requests.
class PortfolioApp extends StatelessWidget {
  const PortfolioApp({
    super.key,
    this.config = AppConfig.development,
    this.repository = const StaticPortfolioRepository(),
  });

  /// What differs per environment. Supplied by `bootstrap()`; defaults to
  /// development so tests and `PortfolioApp()` in isolation still work.
  final AppConfig config;

  /// Injectable so tests (and a future CMS-backed build) can swap the source.
  final PortfolioRepository repository;

  @override
  Widget build(BuildContext context) {
    return MultiRepositoryProvider(
      providers: [
        RepositoryProvider<AppConfig>.value(value: config),
        RepositoryProvider<PortfolioRepository>.value(value: repository),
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
        child: const _PortfolioView(),
      ),
    );
  }
}

class _PortfolioView extends StatelessWidget {
  const _PortfolioView();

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

    return MaterialApp(
      title: config.isDevelopment ? '[DEV] $title' : title,
      debugShowCheckedModeBanner: false,
      themeMode: themeMode,
      theme: AppTheme.light(),
      darkTheme: AppTheme.dark(),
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
      home: const HomePage(),
    );
  }
}
