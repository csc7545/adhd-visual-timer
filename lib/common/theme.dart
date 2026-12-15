import 'package:material_ui/material_ui.dart';

/// Palette: calm pastels for daylight, true black for OLED at night.
class AppColors {
  const AppColors._();

  /// Focus disk (sage). Soft variant is used in dark mode.
  static const Color focus = Color(0xFF6FA79A);
  static const Color focusSoft = Color(0xFFA8CFC4);

  /// Overtime disk (apricot). Warm on purpose: extra time is not an alarm.
  static const Color rest = Color(0xFFDDA383);
  static const Color restSoft = Color(0xFFF0CBB2);

  /// The big action pill. A muted sage instead of the seeded deep teal, so the
  /// start button sits inside the paper palette instead of shouting at it.
  static const Color action = Color(0xFF7BA598);

  /// Light background (warm cream paper) and OLED dark surfaces.
  static const Color paper = Color(0xFFF6F4EE);
  static const Color oledBlack = Color(0xFF000000);
  static const Color oledSurface = Color(0xFF111413);
}

/// Particle colours for the Fibonacci spiral disk.
///
/// Two moods only: the block still owed (sage at the middle, warm gold at the
/// rim) and the block already spent (a paper-tone whisper of the same dots).
/// Overtime keeps the shapes and drops the green, so extra time never looks
/// like a warning light.
class SpiralColors {
  const SpiralColors({
    required this.inner,
    required this.outer,
    required this.faded,
    required this.overtimeInner,
    required this.overtimeOuter,
  });

  final Color inner;
  final Color outer;
  final Color faded;
  final Color overtimeInner;
  final Color overtimeOuter;

  /// Daylight: sage green into warm gold on cream paper.
  static const SpiralColors light = SpiralColors(
    inner: Color(0xFF6FA79A),
    outer: Color(0xFFD8B073),
    faded: Color(0xFFE3DCCB),
    overtimeInner: Color(0xFFE0A279),
    overtimeOuter: Color(0xFFD98E63),
  );

  /// OLED: the same hues lifted so they read on true black, and faded dots sit
  /// just a shade above it instead of glowing grey.
  static const SpiralColors dark = SpiralColors(
    inner: Color(0xFFA8CFC4),
    outer: Color(0xFFE3C68C),
    faded: Color(0xFF252A27),
    overtimeInner: Color(0xFFF0CBB2),
    overtimeOuter: Color(0xFFE2A379),
  );

  static SpiralColors of(BuildContext context) =>
      Theme.of(context).brightness == Brightness.dark ? dark : light;
}

class AppTheme {
  const AppTheme._();

  static ThemeData get light {
    final ColorScheme scheme = ColorScheme.fromSeed(
      seedColor: AppColors.focus,
      brightness: Brightness.light,
    ).copyWith(surface: AppColors.paper);
    return _build(scheme, scaffold: AppColors.paper);
  }

  static ThemeData get dark {
    final ColorScheme scheme = ColorScheme.fromSeed(
      seedColor: AppColors.focus,
      brightness: Brightness.dark,
    ).copyWith(surface: AppColors.oledBlack);
    return _build(scheme, scaffold: AppColors.oledBlack);
  }

  static ThemeData _build(ColorScheme scheme, {required Color scaffold}) {
    final ThemeData base = ThemeData(
      useMaterial3: true,
      colorScheme: scheme,
      scaffoldBackgroundColor: scaffold,
    );
    final TextTheme text = base.textTheme;
    return base.copyWith(
      textTheme: text.copyWith(
        titleLarge: text.titleLarge?.copyWith(fontWeight: FontWeight.w600),
        bodyMedium: text.bodyMedium?.copyWith(height: 1.45),
      ),
      appBarTheme: AppBarTheme(
        backgroundColor: scaffold,
        surfaceTintColor: Colors.transparent,
        elevation: 0,
        centerTitle: false,
      ),
      snackBarTheme: const SnackBarThemeData(behavior: SnackBarBehavior.floating),
      navigationBarTheme: NavigationBarThemeData(
        backgroundColor: scaffold,
        surfaceTintColor: Colors.transparent,
        indicatorColor: scheme.primary.withAlpha(38),
        labelBehavior: NavigationDestinationLabelBehavior.alwaysShow,
      ),
      chipTheme: base.chipTheme.copyWith(
        side: BorderSide.none,
        backgroundColor: scheme.onSurface.withAlpha(14),
        selectedColor: scheme.primary.withAlpha(48),
        shape: const StadiumBorder(),
        labelStyle: text.labelLarge?.copyWith(fontSize: 13, letterSpacing: 0),
        labelPadding: const EdgeInsets.symmetric(horizontal: 2),
        padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
      ),
      filledButtonTheme: FilledButtonThemeData(
        style: FilledButton.styleFrom(
          shape: const StadiumBorder(),
          backgroundColor:
              scheme.brightness == Brightness.dark ? null : AppColors.action,
          foregroundColor:
              scheme.brightness == Brightness.dark ? null : Colors.white,
          textStyle: text.labelLarge?.copyWith(fontSize: 15, fontWeight: FontWeight.w600),
        ),
      ),
      outlinedButtonTheme: OutlinedButtonThemeData(
        style: OutlinedButton.styleFrom(shape: const StadiumBorder()),
      ),
    );
  }

  /// Digits for the countdown. Tabular figures keep every digit the same width,
  /// so the clock does not jitter as the numbers change.
  static TextStyle timeDisplay(Color color) {
    return TextStyle(
      color: color,
      fontSize: 60,
      fontWeight: FontWeight.w300,
      letterSpacing: -2.2,
      height: 1.02,
      fontFeatures: const <FontFeature>[FontFeature.tabularFigures()],
    );
  }
}
