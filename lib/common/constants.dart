/// App-wide constants and the small enums shared across screens.
class AppConstants {
  const AppConstants._();

  static const String appName = 'ADHD Timer';
  static const String appTagline = 'Visual Focus · No Shame';
  static const String appVersion = '0.1.0';

  /// Presets shown on the first screen, in minutes. Ten is the default because
  /// it is the length people actually finish on a bad day.
  static const List<int> presetMinutes = <int>[10, 15, 25, 45];
  static const int defaultPresetMinutes = 10;

  /// Allowed range for a custom preset, in minutes.
  static const int minCustomMinutes = 1;
  static const int maxCustomMinutes = 180;

  /// A block shorter than this is not written to history, in seconds.
  static const int minRecordedSeconds = 60;

  /// How often the disk and the clock are refreshed. The remaining time is
  /// always derived from `DateTime.now()` differences, so a late tick can
  /// never make the timer drift.
  static const Duration tickInterval = Duration(milliseconds: 100);

  /// Soundscape assets. Drop the files into `assets/audio/` and register the
  /// folder in pubspec.yaml to turn the sound toggle into real audio.
  static const String brownNoiseAsset = 'assets/audio/brown_noise.mp3';
  static const String rainAsset = 'assets/audio/rain.mp3';
  static const String campfireAsset = 'assets/audio/campfire.mp3';

  /// Local storage keys (shared_preferences).
  static const String sessionsKey = 'focus_sessions_v1';

  /// History is capped so the single JSON string stays small.
  static const int maxStoredSessions = 1000;
}

/// A background soundscape, selectable from the timer screen.
enum SoundOption {
  none('Silence', 'Silence', null),
  brown('Brown noise', 'Brown', AppConstants.brownNoiseAsset),
  rain('Rain', 'Rain', AppConstants.rainAsset),
  campfire('Campfire', 'Fire', AppConstants.campfireAsset);

  const SoundOption(this.label, this.shortLabel, this.assetPath);

  /// Full name, used where there is room: spoken labels and the settings copy.
  final String label;

  /// One word for the 52 px control deck: `Silence` · `Brown` · `Rain` · `Fire`.
  /// The deck has no second line to explain `Brown noise` in, so it does not try.
  final String shortLabel;

  /// Asset to loop, or null for silence.
  final String? assetPath;
}
