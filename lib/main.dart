import 'package:portfolio/bootstrap.dart';
import 'package:portfolio/core/config/app_config.dart';

/// Default entry point: reads `--dart-define=ENV`, falling back to development.
///
/// This is what a bare `flutter run` (or your IDE's play button) uses. For an
/// explicit environment, target the dedicated entry points instead:
///
/// ```sh
/// flutter run -t lib/main_development.dart --flavor development
/// flutter build web --release -t lib/main_production.dart
/// ```
void main() => bootstrap(AppConfig.fromDartDefine());
