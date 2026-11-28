import 'package:flutter/material.dart';
import 'package:riverpod_annotation/riverpod_annotation.dart';

import '../storage/settings_repository.dart';

part 'theme_provider.g.dart';

/// What the user picked in Settings -> App theme.
///
/// [ThemeMode] alone cannot say "pink": Flutter's mode only chooses between a
/// light and a dark [ThemeData]. Pink is a light-brightness palette, so it maps
/// to [ThemeMode.light] and swaps which light theme the app hands MaterialApp.
enum AppThemeChoice {
  system,
  dark,
  light,
  pink;

  ThemeMode get themeMode => switch (this) {
    AppThemeChoice.system => ThemeMode.system,
    AppThemeChoice.dark => ThemeMode.dark,
    AppThemeChoice.light || AppThemeChoice.pink => ThemeMode.light,
  };

  static AppThemeChoice fromThemeMode(ThemeMode mode) => switch (mode) {
    ThemeMode.system => AppThemeChoice.system,
    ThemeMode.dark => AppThemeChoice.dark,
    ThemeMode.light => AppThemeChoice.light,
  };
}

@Riverpod(keepAlive: true)
class AppThemeSelection extends _$AppThemeSelection {
  late SettingsRepository _repository;

  @override
  AppThemeChoice build() {
    _repository = ref.watch(settingsRepositoryProvider);
    // Dark is the app's default, not a per-device guess. This used to branch
    // on [deviceProfileProvider] - dark while it was still resolving, dark on
    // a television, system everywhere else - which meant the splash, which is
    // dark, handed over to a white first frame on a light-themed phone, and
    // the answer changed halfway through boot as the profile arrived.
    // System is still one click away in Settings; it is just no longer what
    // you get without asking.
    return _parse(_repository.getThemeMode());
  }

  Future<void> setChoice(AppThemeChoice choice) async {
    state = choice;
    await _repository.saveThemeMode(choice.name);
  }

  Future<void> setThemeMode(ThemeMode mode) =>
      setChoice(AppThemeChoice.fromThemeMode(mode));

  AppThemeChoice _parse(String? mode) {
    switch (mode) {
      case 'light':
        return AppThemeChoice.light;
      case 'system':
        return AppThemeChoice.system;
      case 'pink':
        return AppThemeChoice.pink;
      // 'dark', nothing saved yet, and anything no release ever wrote.
      // Storage outlives downgrades and hand-editing, so an unrecognised value
      // is reachable; it says no more than an absent one does, and lands in
      // the same place.
      case 'dark':
      default:
        return AppThemeChoice.dark;
    }
  }
}

/// The [ThemeMode] MaterialApp needs, derived from [appThemeSelectionProvider].
@Riverpod(keepAlive: true)
ThemeMode appThemeMode(Ref ref) =>
    ref.watch(appThemeSelectionProvider).themeMode;
