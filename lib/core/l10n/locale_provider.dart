import 'dart:ui';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../constants/app_config.dart';
import '../providers.dart';

/// The language chosen in Settings (`''` = follow the phone).
class LocaleNotifier extends Notifier<String> {
  @override
  String build() => ref.watch(sessionStoreProvider).language;

  Future<void> setLanguage(String code) async {
    await ref.read(sessionStoreProvider).saveLanguage(code);
    state = code;
  }
}

final localeSettingProvider = NotifierProvider<LocaleNotifier, String>(LocaleNotifier.new);

/// The locale the app uses: the saved choice, else the phone language when supported, else English.
final localeProvider = Provider<Locale>((ref) {
  final saved = ref.watch(localeSettingProvider);
  if (saved.isNotEmpty && AppConfig.supportedLanguages.contains(saved)) return Locale(saved);
  final device = PlatformDispatcher.instance.locale.languageCode;
  return Locale(AppConfig.supportedLanguages.contains(device) ? device : 'en');
});

/// Language code sent as `Accept-Language`.
final languageCodeProvider = Provider<String>((ref) => ref.watch(localeProvider).languageCode);

/// Theme mode chosen in Settings.
class ThemeModeNotifier extends Notifier<ThemeMode> {
  @override
  ThemeMode build() => switch (ref.watch(sessionStoreProvider).themeMode) {
        'light' => ThemeMode.light,
        'dark' => ThemeMode.dark,
        _ => ThemeMode.system,
      };

  Future<void> setMode(ThemeMode mode) async {
    await ref.read(sessionStoreProvider).saveThemeMode(mode.name);
    state = mode;
  }
}

final themeModeProvider = NotifierProvider<ThemeModeNotifier, ThemeMode>(ThemeModeNotifier.new);
