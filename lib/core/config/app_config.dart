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

/// Where the site's content comes from.
enum ContentSource {
  /// The portfolio-backend API at [AppConfig.apiBaseUrl]. The default.
  api,

  /// The copy compiled into the app
  /// (`features/portfolio/data/sources/portfolio_config.dart`). Works with no
  /// backend running: `--dart-define=BUNDLED_CONTENT=true`.
  bundled,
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
    required this.enableNetworkLogging,
    required this.enableCrashReporting,
    required this.enableAnalytics,
    required this.showEnvironmentBadge,
    this.contentSource = ContentSource.api,
    this.simulatedLoadDelay = Duration.zero,
  });

  /// `--dart-define=BUNDLED_CONTENT=true` skips the API entirely.
  static const ContentSource _contentSource =
      bool.fromEnvironment('BUNDLED_CONTENT')
      ? ContentSource.bundled
      : ContentSource.api;

  /// Debug-friendly defaults: log everything, ship nothing anywhere.
  static const AppConfig development = AppConfig(
    environment: Environment.development,
    appName: 'Portfolio Dev',
    // portfolio-backend's `npm run dev`. On the Android emulator, localhost is
    // rewritten to the host machine (10.0.2.2) automatically.
    apiBaseUrl: String.fromEnvironment(
      'API_BASE_URL',
      defaultValue: 'http://localhost:3000',
    ),
    contentSource: _contentSource,
    enableBlocLogging: true,
    enableNetworkLogging: true,
    enableCrashReporting: false,
    enableAnalytics: false,
    showEnvironmentBadge: true,
    // Bump this (e.g. 800ms) when you want to look at the loading state.
    // Applies to bundled content only.
    simulatedLoadDelay: Duration.zero,
  );

  /// Store / website build: quiet logs, reporting on, no badge.
  static const AppConfig production = AppConfig(
    environment: Environment.production,
    appName: 'Portfolio',
    // Set at build time: --dart-define=API_BASE_URL=https://api.yourname.dev
    // (`make web API_BASE_URL=…` passes it through).
    apiBaseUrl: String.fromEnvironment(
      'API_BASE_URL',
      defaultValue: 'https://api.example.com', // TODO: your API's domain
    ),
    contentSource: _contentSource,
    enableBlocLogging: false,
    enableNetworkLogging: false,
    enableCrashReporting: true,
    enableAnalytics: true,
    showEnvironmentBadge: false,
  );

  final Environment environment;

  /// Used for the window/tab title and the About dialog.
  final String appName;

  /// Origin of the portfolio-backend API, without a trailing `/api`.
  final String apiBaseUrl;

  /// Whether content comes from the API or the copy bundled into the app.
  final ContentSource contentSource;

  final bool enableBlocLogging;

  /// Logs every API request and response (method, URL, status, timing).
  final bool enableNetworkLogging;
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
