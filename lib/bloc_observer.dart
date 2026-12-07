import 'dart:developer' as developer;

import 'package:bloc/bloc.dart';

/// Logs every bloc transition when [enabled].
///
/// Wired up in `bootstrap()` from `AppConfig.enableBlocLogging`: on in
/// development, off in production.
class AppBlocObserver extends BlocObserver {
  const AppBlocObserver({this.enabled = false});

  final bool enabled;

  @override
  void onChange(BlocBase<dynamic> bloc, Change<dynamic> change) {
    super.onChange(bloc, change);
    if (enabled) {
      developer.log('${bloc.runtimeType}: $change', name: 'bloc');
    }
  }

  @override
  void onError(BlocBase<dynamic> bloc, Object error, StackTrace stackTrace) {
    // Errors are logged in both environments — they're never noise.
    developer.log(
      '${bloc.runtimeType} error',
      name: 'bloc',
      error: error,
      stackTrace: stackTrace,
    );
    super.onError(bloc, error, stackTrace);
  }
}
