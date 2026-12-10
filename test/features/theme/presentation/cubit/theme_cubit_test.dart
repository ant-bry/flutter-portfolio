import 'package:bloc_test/bloc_test.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:portfolio/features/theme/presentation/cubit/theme_cubit.dart';

void main() {
  group('ThemeCubit', () {
    test('defaults to the system setting', () {
      expect(ThemeCubit().state, ThemeMode.system);
    });

    blocTest<ThemeCubit, ThemeMode>(
      'toggling while showing dark switches to light',
      build: ThemeCubit.new,
      act: (cubit) => cubit.toggle(Brightness.dark),
      expect: () => [ThemeMode.light],
    );

    blocTest<ThemeCubit, ThemeMode>(
      'toggling while showing light switches to dark',
      build: ThemeCubit.new,
      act: (cubit) => cubit.toggle(Brightness.light),
      expect: () => [ThemeMode.dark],
    );

    blocTest<ThemeCubit, ThemeMode>(
      'setMode emits the requested mode',
      build: ThemeCubit.new,
      act: (cubit) => cubit.setMode(ThemeMode.dark),
      expect: () => [ThemeMode.dark],
    );
  });
}
