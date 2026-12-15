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

  /// Light background (cream paper) and OLED dark surfaces.
  static const Color paper = Color(0xFFF7F4EF);
  static const Color oledBlack = Color(0xFF000000);
  static const Color oledSurface = Color(0xFF111413);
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
        labelStyle: text.labelLarge,
      ),
    );
  }

  /// Digits for the countdown. Tabular figures keep every digit the same width,
  /// so the clock does not jitter as the numbers change.
  static TextStyle timeDisplay(Color color) {
    return TextStyle(
      color: color,
      fontSize: 56,
      fontWeight: FontWeight.w300,
      letterSpacing: -1.5,
      height: 1.05,
      fontFeatures: const <FontFeature>[FontFeature.tabularFigures()],
    );
  }
}
