import 'package:material_ui/material_ui.dart';

import 'tokens.dart';

export 'tokens.dart';

/// Assembles the two [ThemeData]s from the tokens in `tokens.dart`.
///
/// Nothing here invents a value: every radius, stroke and colour is a token, so
/// the theme and the screens can never drift apart.
class AppTheme {
  const AppTheme._();

  /// Preview-only: `flutter test` paints text with the Ahem test font unless a
  /// family is named, which turns every screenshot into grey squares. The golden
  /// harness sets this to `Roboto`; the app leaves it null so each platform keeps
  /// its own sans (SF Pro on iOS, Roboto on Android).
  @visibleForTesting
  static String? previewFontFamily;

  static ThemeData get light => _build(AppPalette.light, Brightness.light);

  static ThemeData get dark => _build(AppPalette.dark, Brightness.dark);

  static ThemeData _build(AppPalette p, Brightness brightness) {
    final ColorScheme scheme = ColorScheme(
      brightness: brightness,
      primary: p.sage,
      onPrimary: p.ctaLabel,
      secondary: p.amber,
      onSecondary: p.ink,
      error: p.ink,
      onError: p.canvas,
      surface: p.surface,
      onSurface: p.ink,
      surfaceContainerHighest: p.sunken,
      onSurfaceVariant: p.inkMuted,
      outline: p.hairline,
      outlineVariant: p.divider,
    );

    final ThemeData base = ThemeData(
      useMaterial3: true,
      colorScheme: scheme,
      scaffoldBackgroundColor: p.canvas,
      canvasColor: p.canvas,
      fontFamily: previewFontFamily,
      splashFactory: InkRipple.splashFactory,
      visualDensity: VisualDensity.standard,
    );

    final TextTheme text =
        base.textTheme
            .copyWith(
              headlineSmall: AppText.screenTitle.copyWith(color: p.ink),
              titleMedium: AppText.sectionTitle.copyWith(color: p.ink),
              bodyMedium: AppText.body.copyWith(color: p.ink),
              bodySmall: AppText.meta.copyWith(color: p.inkMuted),
              labelLarge: AppText.segment.copyWith(color: p.ink),
              labelSmall: AppText.eyebrow.copyWith(color: p.inkFaint),
            )
            .apply(
              bodyColor: p.ink,
              displayColor: p.ink,
              fontFamily: previewFontFamily,
            );

    final BorderRadius card = BorderRadius.circular(AppRadius.card);
    final BorderRadius control = BorderRadius.circular(AppRadius.control);

    return base.copyWith(
      textTheme: text,
      extensions: <ThemeExtension<dynamic>>[p],
      scaffoldBackgroundColor: p.canvas,
      dividerTheme: DividerThemeData(
        color: p.divider,
        thickness: AppStroke.hairline,
        space: AppStroke.hairline,
      ),
      iconTheme: IconThemeData(color: p.inkMuted, size: 20),
      appBarTheme: AppBarTheme(
        backgroundColor: p.canvas,
        surfaceTintColor: Colors.transparent,
        elevation: 0,
        centerTitle: false,
      ),
      snackBarTheme: SnackBarThemeData(
        behavior: SnackBarBehavior.floating,
        backgroundColor: p.ink,
        contentTextStyle: AppText.body.copyWith(color: p.canvas),
        elevation: 0,
        shape: RoundedRectangleBorder(borderRadius: card),
        insetPadding: const EdgeInsets.fromLTRB(
          AppSpace.page,
          0,
          AppSpace.page,
          AppSpace.dockReserve + AppSpace.sm,
        ),
      ),
      dialogTheme: DialogThemeData(
        backgroundColor: p.surface,
        surfaceTintColor: Colors.transparent,
        elevation: 0,
        shape: RoundedRectangleBorder(
          borderRadius: card,
          side: BorderSide(color: p.hairline, width: AppStroke.hairline),
        ),
        titleTextStyle: AppText.dialogTitle.copyWith(color: p.ink),
        contentTextStyle: AppText.body.copyWith(color: p.inkMuted),
        shadowColor: p.shadow,
      ),
      textButtonTheme: TextButtonThemeData(
        style: TextButton.styleFrom(
          foregroundColor: p.ink,
          textStyle: AppText.body.copyWith(
            fontWeight: FontWeight.w600,
            fontSize: 13,
          ),
          shape: RoundedRectangleBorder(borderRadius: control),
          splashFactory: NoSplash.splashFactory,
        ),
      ),
      filledButtonTheme: FilledButtonThemeData(
        style: FilledButton.styleFrom(
          backgroundColor: p.ctaBg,
          foregroundColor: p.ctaLabel,
          elevation: 0,
          splashFactory: NoSplash.splashFactory,
          shape: RoundedRectangleBorder(borderRadius: control),
          textStyle: AppText.button,
        ),
      ),
      popupMenuTheme: PopupMenuThemeData(
        color: p.surface,
        surfaceTintColor: Colors.transparent,
        elevation: 0,
        shape: RoundedRectangleBorder(
          borderRadius: card,
          side: BorderSide(color: p.hairline, width: AppStroke.hairline),
        ),
        textStyle: AppText.rowTitle.copyWith(color: p.ink),
      ),
      inputDecorationTheme: InputDecorationTheme(
        filled: false,
        hintStyle: AppText.body.copyWith(color: p.inkFaint),
        suffixStyle: AppText.meta.copyWith(color: p.inkFaint),
        enabledBorder: UnderlineInputBorder(
          borderSide: BorderSide(
            color: p.hairline,
            width: AppStroke.hairline,
          ),
        ),
        focusedBorder: UnderlineInputBorder(
          borderSide: BorderSide(color: p.sage, width: AppStroke.focus),
        ),
        contentPadding: const EdgeInsets.symmetric(vertical: AppSpace.sm),
      ),
      textSelectionTheme: TextSelectionThemeData(
        cursorColor: p.sage,
        selectionColor: p.sageWash(20),
        selectionHandleColor: p.sage,
      ),
    );
  }
}
