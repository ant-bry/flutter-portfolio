import 'package:flutter/foundation.dart';

/// The two environments this app ships in.
enum Environment {
  /// Local work: debugging, hot reload, tests. Verbose logging, no analytics.
  development('development', 'DEV'),

  /// What goes to the App Store, Play Store and the live website.
  production('production', 'PROD');

  const Environment(this.key, this.shortLabel);

  /// Value passed as `--dart-define=ENV=<key>`.
  final String key;

  /// Shown on the on-screen badge.
  final String shortLabel;
}

/// Everything that differs between environments.
///
/// Read it anywhere in the widget tree with `context.read<AppConfig>()`, or
/// from plain Dart with the instance handed to `bootstrap()`.
///
/// Add a field here rather than sprinkling `kDebugMode` checks through the
/// codebase — that keeps "what changes per environment" answerable in one file.
@immutable
class AppConfig {
  const AppConfig({
    required this.environment,
    required this.appName,
    required this.apiBaseUrl,
    required this.enableBlocLogging,
    required this.enableCrashReporting,
    required this.enableAnalytics,
    required this.showEnvironmentBadge,
    this.simulatedLoadDelay = Duration.zero,
  });

  /// Debug-friendly defaults: log everything, ship nothing anywhere.
  static const AppConfig development = AppConfig(
    environment: Environment.development,
    appName: 'Portfolio Dev',
    apiBaseUrl: 'http://localhost:8080',
    enableBlocLogging: true,
    enableCrashReporting: false,
    enableAnalytics: false,
    showEnvironmentBadge: true,
    // Bump this (e.g. 800ms) when you want to look at the loading state.
    simulatedLoadDelay: Duration.zero,
  );

  /// Store / website build: quiet logs, reporting on, no badge.
  static const AppConfig production = AppConfig(
    environment: Environment.production,
    appName: 'Portfolio',
    apiBaseUrl: 'https://api.example.com', // TODO: your endpoint, if any
    enableBlocLogging: false,
    enableCrashReporting: true,
    enableAnalytics: true,
    showEnvironmentBadge: false,
  );

  final Environment environment;

  /// Used for the window/tab title and the About dialog.
  final String appName;

  /// Base URL for a future API-backed `PortfolioRepository`.
  final String apiBaseUrl;

  final bool enableBlocLogging;
  final bool enableCrashReporting;
  final bool enableAnalytics;

  /// Draws the small "DEV" pill so you never mistake one build for the other.
  final bool showEnvironmentBadge;

  /// Artificial delay on content loading, for eyeballing the loading state.
  final Duration simulatedLoadDelay;

  bool get isDevelopment => environment == Environment.development;
  bool get isProduction => environment == Environment.production;

  /// Resolves the config from `--dart-define=ENV=...`, defaulting to
  /// development so a bare `flutter run` still works.
  ///
  /// The dedicated entry points (`main_development.dart`,
  /// `main_production.dart`) pass their config explicitly instead.
  static AppConfig fromDartDefine() {
    const key = String.fromEnvironment('ENV', defaultValue: 'development');
    return switch (key) {
      'production' || 'prod' => production,
      'development' || 'dev' => development,
      _ => throw ArgumentError.value(
        key,
        'ENV',
        'Unknown environment. Use "development" or "production".',
      ),
    };
  }

  @override
  String toString() => 'AppConfig(${environment.key})';
}
