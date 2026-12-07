import 'dart:async';
import 'dart:developer' as developer;

import 'package:bloc/bloc.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';

import 'app.dart';
import 'bloc_observer.dart';
import 'config/app_config.dart';
import 'data/portfolio_repository.dart';

/// Shared startup path for every environment.
///
/// Both entry points call this; the only difference between them is the
/// [AppConfig] they hand over.
Future<void> bootstrap(AppConfig config) async {
  WidgetsFlutterBinding.ensureInitialized();

  Bloc.observer = AppBlocObserver(enabled: config.enableBlocLogging);

  // Framework errors (build/layout/paint).
  FlutterError.onError = (details) {
    FlutterError.presentError(details);
    _report(config, details.exception, details.stack);
  };

  // Errors that escape the framework, including async ones.
  PlatformDispatcher.instance.onError = (error, stack) {
    _report(config, error, stack);
    return true;
  };

  if (config.isDevelopment) {
    developer.log(
      'Starting ${config.appName} in ${config.environment.key} '
      '(${kReleaseMode
          ? 'release'
          : kProfileMode
          ? 'profile'
          : 'debug'} mode)',
      name: 'bootstrap',
    );
  }

  runApp(
    PortfolioApp(
      config: config,
      repository: StaticPortfolioRepository(delay: config.simulatedLoadDelay),
    ),
  );
}

void _report(AppConfig config, Object error, StackTrace? stack) {
  if (config.enableCrashReporting) {
    // TODO: forward to Crashlytics / Sentry here. Left out on purpose so the
    // template ships without a vendor dependency.
    return;
  }
  developer.log(
    'Uncaught error',
    name: 'bootstrap',
    error: error,
    stackTrace: stack,
  );
}
