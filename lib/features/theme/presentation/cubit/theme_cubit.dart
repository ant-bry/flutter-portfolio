import 'package:bloc/bloc.dart';
import 'package:flutter/material.dart';

/// Holds the app's [ThemeMode].
///
/// Starts on [ThemeMode.system] so first-time visitors get whatever their OS
/// is set to; the nav toggle then pins an explicit choice.
///
/// To remember the choice between visits, swap this for a `HydratedCubit`
/// (package:hydrated_bloc) — the API stays identical.
class ThemeCubit extends Cubit<ThemeMode> {
  ThemeCubit({ThemeMode initialMode = ThemeMode.system}) : super(initialMode);

  /// [currentBrightness] is what the user is actually looking at, which is what
  /// makes the toggle behave correctly while the mode is still `system`.
  void toggle(Brightness currentBrightness) {
    emit(
      currentBrightness == Brightness.dark ? ThemeMode.light : ThemeMode.dark,
    );
  }

  void setMode(ThemeMode mode) => emit(mode);
}
