import 'package:material_ui/material_ui.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

/// In-memory settings for the skeleton.
///
/// Persisting these to shared_preferences is week 2 of the roadmap; the screens
/// already read and write here, so switching the storage later is one provider.
@immutable
class AppSettings {
  const AppSettings({
    this.themeMode = ThemeMode.system,
    this.haptics = true,
    this.keepScreenOn = true,
  });

  final ThemeMode themeMode;
  final bool haptics;
  final bool keepScreenOn;

  AppSettings copyWith({
    ThemeMode? themeMode,
    bool? haptics,
    bool? keepScreenOn,
  }) {
    return AppSettings(
      themeMode: themeMode ?? this.themeMode,
      haptics: haptics ?? this.haptics,
      keepScreenOn: keepScreenOn ?? this.keepScreenOn,
    );
  }
}

class SettingsNotifier extends Notifier<AppSettings> {
  @override
  AppSettings build() => const AppSettings();

  void setThemeMode(ThemeMode mode) => state = state.copyWith(themeMode: mode);

  void setHaptics(bool enabled) => state = state.copyWith(haptics: enabled);

  void setKeepScreenOn(bool enabled) =>
      state = state.copyWith(keepScreenOn: enabled);
}

final NotifierProvider<SettingsNotifier, AppSettings> settingsProvider =
    NotifierProvider<SettingsNotifier, AppSettings>(SettingsNotifier.new);
