import 'package:bloc_test/bloc_test.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mobile/core/theme/theme_cubit.dart';
import 'package:shared_preferences/shared_preferences.dart';

void main() {
  group('ThemeCubit', () {
    test('initial state is ThemeMode.system by default', () {
      expect(ThemeCubit().state, ThemeMode.system);
    });

    blocTest<ThemeCubit, ThemeMode>(
      'toggles from light to dark',
      build: () => ThemeCubit(initialMode: ThemeMode.light),
      act: (cubit) => cubit.toggleTheme(),
      expect: () => [ThemeMode.dark],
    );

    blocTest<ThemeCubit, ThemeMode>(
      'toggles from dark to light',
      build: () => ThemeCubit(initialMode: ThemeMode.dark),
      act: (cubit) => cubit.toggleTheme(),
      expect: () => [ThemeMode.light],
    );

    blocTest<ThemeCubit, ThemeMode>(
      'sets explicit theme',
      build: () => ThemeCubit(),
      act: (cubit) => cubit.setTheme(ThemeMode.dark),
      expect: () => [ThemeMode.dark],
    );

    test('persists and restores theme mode from SharedPreferences', () async {
      SharedPreferences.setMockInitialValues({});
      final prefs = await SharedPreferences.getInstance();

      final cubit1 = ThemeCubit(preferences: prefs);
      expect(cubit1.state, ThemeMode.system);

      cubit1.toggleTheme();
      expect(cubit1.state, ThemeMode.dark);
      await cubit1.close();

      final cubit2 = ThemeCubit(preferences: prefs);
      expect(cubit2.state, ThemeMode.dark);
      await cubit2.close();
    });
  });
}
