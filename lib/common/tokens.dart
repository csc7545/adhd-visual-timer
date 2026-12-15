import 'package:material_ui/material_ui.dart';

/// The design system's numbers, in one file.
///
/// This is the only place in the app where a spacing value, a corner radius, a
/// colour or a type size may be written down. Anything under `lib/screens/**`
/// reads these tokens (or a widget in `lib/widgets/**` that reads them) and
/// nothing else: no `Color(0x…)`, no `BorderRadius.circular(…)`, no invented
/// gap. That rule is what keeps three screens looking like one product, and it
/// is enforced by `DESIGN.md` §11 and `test/app_test.dart`.

/// The 4-point spacing scale. Every gap, pad and inset comes from here.
class AppSpace {
  const AppSpace._();

  /// 4 — the hair between a value and its unit.
  static const double xs = 4;

  /// 8 — label to field, eyebrow to title.
  static const double sm = 8;

  /// 12 — inside a card, between sibling controls.
  static const double md = 12;

  /// 16 — card to card, header to first block, page top.
  static const double lg = 16;

  /// 24 — between sections on a scrolling page.
  static const double xl = 24;

  /// 32 — the widest breath the layout ever takes.
  static const double xxl = 32;

  /// Horizontal page padding on phones.
  static const double page = 22;

  /// Horizontal page padding on tablets.
  static const double pageWide = 32;

  /// Bottom padding every scroll view reserves for the floating dock.
  static const double dockReserve = 96;
}

/// Four radii, one family. A screen may only use these through a widget.
class AppRadius {
  const AppRadius._();

  /// 10 — a surface *inside* another surface: the active segment on its track,
  /// a chip inside a card.
  static const double inner = 10;

  /// 14 — every interactive surface: primary button, sound capsule, preset
  /// track, icon button, dock capsule, heatmap bar.
  static const double control = 14;

  /// 16 — every card and floating sheet: bento tiles, inset groups, dialogs,
  /// snackbars, popups.
  static const double card = 16;

  /// 20 — the floating dock shell, and nothing else.
  static const double dock = 20;

  /// Fully round, reserved for circles: switch track, knobs and dots.
  static const double full = 999;
}

/// Border weights. One hairline everywhere; [focus] only on a focused field.
class AppStroke {
  const AppStroke._();

  /// 1.0 — the single edge weight of the app.
  static const double hairline = 1.0;

  /// 1.4 — a focused text field underline.
  static const double focus = 1.4;
}

/// The two palettes: warm paper for daylight, deep obsidian for OLED at night.
///
/// Chrome is deliberately colourless — hairlines and paper fills carry the
/// structure — so [sage] stays the one saturated thing on screen: active state,
/// collected data, "now".
@immutable
class AppPalette extends ThemeExtension<AppPalette> {
  const AppPalette({
    required this.canvas,
    required this.surface,
    required this.sunken,
    required this.activeFill,
    required this.hairline,
    required this.divider,
    required this.ink,
    required this.inkMuted,
    required this.inkFaint,
    required this.sage,
    required this.amber,
    required this.ctaBg,
    required this.ctaLabel,
    required this.shadow,
    required this.dockFill,
  });

  /// App background, behind every screen.
  final Color canvas;

  /// Cards, raised rows, the active segment, the dock's base fill.
  final Color surface;

  /// Track of segmented controls, switch off-state, empty heatmap bar.
  final Color sunken;

  /// The tinted surface of an active item: sage at low strength, as a token so
  /// "active" looks the same in the dock, a segment and a heatmap column.
  final Color activeFill;

  /// The 1 px border around every card, capsule and the dock.
  final Color hairline;

  /// The 1 px separator *inside* cards and lists.
  final Color divider;

  /// Primary text and icons.
  final Color ink;

  /// Secondary text, inactive segment labels.
  final Color inkMuted;

  /// Eyebrows, captions, metadata.
  final Color inkFaint;

  /// The one accent: active states, collected data, "now".
  final Color sage;

  /// Overtime and unfinished blocks. Never a warning.
  final Color amber;

  /// Primary action surface.
  final Color ctaBg;
  final Color ctaLabel;

  /// The only shadow colour in the app.
  final Color shadow;

  /// The dock's translucent fill, on top of its blur.
  final Color dockFill;

  static const AppPalette light = AppPalette(
    canvas: Color(0xFFF7F5F0),
    surface: Color(0xFFFFFFFF),
    sunken: Color(0xFFEDEAE1),
    activeFill: Color(0xFFDCE9E3),
    hairline: Color(0xFFE7E3DA),
    divider: Color(0xFFEFECE5),
    ink: Color(0xFF18181B),
    inkMuted: Color(0xFF6B6B70),
    inkFaint: Color(0xFF9A968C),
    sage: Color(0xFF4A7C6F),
    amber: Color(0xFFD49B4B),
    ctaBg: Color(0xFF18181B),
    ctaLabel: Color(0xFFFCFAF4),
    shadow: Color(0x0A1C1C1E),
    dockFill: Color(0xC7FFFFFF),
  );

  static const AppPalette dark = AppPalette(
    canvas: Color(0xFF0B0C0E),
    surface: Color(0xFF141519),
    sunken: Color(0xFF1C1E22),
    activeFill: Color(0xFF1D2B26),
    hairline: Color(0xFF26282D),
    divider: Color(0xFF1F2126),
    ink: Color(0xFFF4F1EA),
    inkMuted: Color(0xFFA5A29A),
    inkFaint: Color(0xFF6E6C68),
    sage: Color(0xFF8FBFAF),
    amber: Color(0xFFE4B678),
    ctaBg: Color(0xFFF4F1EA),
    ctaLabel: Color(0xFF16171A),
    shadow: Color(0x66000000),
    dockFill: Color(0xCC141519),
  );

  bool get isDark => canvas.computeLuminance() < 0.2;

  static AppPalette of(BuildContext context) =>
      Theme.of(context).extension<AppPalette>() ?? light;

  /// A sage mark at [percent] strength (28 = a low heatmap day).
  Color sageWash(int percent) =>
      sage.withAlpha((255 * percent / 100).round());

  @override
  AppPalette copyWith({
    Color? canvas,
    Color? surface,
    Color? sunken,
    Color? activeFill,
    Color? hairline,
    Color? divider,
    Color? ink,
    Color? inkMuted,
    Color? inkFaint,
    Color? sage,
    Color? amber,
    Color? ctaBg,
    Color? ctaLabel,
    Color? shadow,
    Color? dockFill,
  }) {
    return AppPalette(
      canvas: canvas ?? this.canvas,
      surface: surface ?? this.surface,
      sunken: sunken ?? this.sunken,
      activeFill: activeFill ?? this.activeFill,
      hairline: hairline ?? this.hairline,
      divider: divider ?? this.divider,
      ink: ink ?? this.ink,
      inkMuted: inkMuted ?? this.inkMuted,
      inkFaint: inkFaint ?? this.inkFaint,
      sage: sage ?? this.sage,
      amber: amber ?? this.amber,
      ctaBg: ctaBg ?? this.ctaBg,
      ctaLabel: ctaLabel ?? this.ctaLabel,
      shadow: shadow ?? this.shadow,
      dockFill: dockFill ?? this.dockFill,
    );
  }

  @override
  AppPalette lerp(covariant AppPalette? other, double t) {
    if (other == null) return this;
    return AppPalette(
      canvas: Color.lerp(canvas, other.canvas, t)!,
      surface: Color.lerp(surface, other.surface, t)!,
      sunken: Color.lerp(sunken, other.sunken, t)!,
      activeFill: Color.lerp(activeFill, other.activeFill, t)!,
      hairline: Color.lerp(hairline, other.hairline, t)!,
      divider: Color.lerp(divider, other.divider, t)!,
      ink: Color.lerp(ink, other.ink, t)!,
      inkMuted: Color.lerp(inkMuted, other.inkMuted, t)!,
      inkFaint: Color.lerp(inkFaint, other.inkFaint, t)!,
      sage: Color.lerp(sage, other.sage, t)!,
      amber: Color.lerp(amber, other.amber, t)!,
      ctaBg: Color.lerp(ctaBg, other.ctaBg, t)!,
      ctaLabel: Color.lerp(ctaLabel, other.ctaLabel, t)!,
      shadow: Color.lerp(shadow, other.shadow, t)!,
      dockFill: Color.lerp(dockFill, other.dockFill, t)!,
    );
  }
}

/// The type scale. Colours are applied with `copyWith`.
class AppText {
  const AppText._();

  /// `25:00` inside the disk: light, tight, tabular.
  static const TextStyle clock = TextStyle(
    fontSize: 64,
    fontWeight: FontWeight.w300,
    letterSpacing: -1.5,
    height: 1.0,
    fontFeatures: <FontFeature>[FontFeature.tabularFigures()],
  );

  /// The page title on every screen: `Right now`, `Your focus`, `Settings`.
  static const TextStyle screenTitle = TextStyle(
    fontSize: 28,
    fontWeight: FontWeight.w700,
    letterSpacing: -0.6,
    height: 1.15,
  );

  static const TextStyle sectionTitle = TextStyle(
    fontSize: 15,
    fontWeight: FontWeight.w600,
    letterSpacing: -0.2,
    height: 1.25,
  );

  /// Bento values: big, light, tabular.
  static const TextStyle cardValue = TextStyle(
    fontSize: 34,
    fontWeight: FontWeight.w400,
    letterSpacing: -1.2,
    height: 1.05,
    fontFeatures: <FontFeature>[FontFeature.tabularFigures()],
  );

  static const TextStyle rowTitle = TextStyle(
    fontSize: 13.5,
    fontWeight: FontWeight.w500,
    height: 1.3,
  );

  /// A dialog heading (`Clear history?`).
  static const TextStyle dialogTitle = TextStyle(
    fontSize: 17,
    fontWeight: FontWeight.w600,
    height: 1.3,
  );

  static const TextStyle body = TextStyle(fontSize: 12.5, height: 1.45);

  static const TextStyle meta = TextStyle(fontSize: 11, height: 1.35);

  static const TextStyle unit = TextStyle(fontSize: 12, height: 1.1);

  /// Segment label (`25`, `System`).
  static const TextStyle segment = TextStyle(fontSize: 13, height: 1.0);

  /// The primary button label (`Start focus`).
  static const TextStyle button = TextStyle(
    fontSize: 15,
    fontWeight: FontWeight.w600,
    height: 1.0,
  );

  /// The quiet line under the disk.
  static const TextStyle hint = TextStyle(fontSize: 11.5, height: 1.35);

  /// Footers, weekday labels and the trailing plan of a history row.
  static const TextStyle footnote = TextStyle(fontSize: 10.5, height: 1.3);

  /// The custom-length field inside the dialog.
  static const TextStyle fieldValue = TextStyle(
    fontSize: 22,
    fontWeight: FontWeight.w400,
    height: 1.1,
    fontFeatures: <FontFeature>[FontFeature.tabularFigures()],
  );

  /// `TODAY`, `APPEARANCE`. Uppercase, tracked +1.8.
  static const TextStyle eyebrow = TextStyle(
    fontSize: 10,
    fontWeight: FontWeight.w600,
    letterSpacing: 1.8,
    height: 1.0,
  );

  /// `25 MIN FOCUS` inside the disk.
  static const TextStyle diskCaption = TextStyle(
    fontSize: 10,
    fontWeight: FontWeight.w600,
    letterSpacing: 2.6,
    height: 1.0,
  );

  /// `ELAPSED 00:00 · 233 DOTS LEFT`.
  static const TextStyle metaLine = TextStyle(
    fontSize: 10,
    fontWeight: FontWeight.w600,
    letterSpacing: 1.4,
    height: 1.0,
  );

  /// Any numeral that changes gets tabular figures, so nothing shifts by a pixel
  /// when a 1 becomes a 7.
  static TextStyle tabular(TextStyle base) => base.copyWith(
    fontFeatures: const <FontFeature>[FontFeature.tabularFigures()],
  );
}

/// Particle colours for the Fibonacci spiral disk.
///
/// Two moods only: the block still owed (sage in the middle into warm gold at
/// the rim) and the block already spent (a paper-tone whisper of the same dots).
/// Overtime drops the green so extra time never looks like a warning light.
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

  static const SpiralColors light = SpiralColors(
    inner: Color(0xFF5C8F80),
    outer: Color(0xFFC9A063),
    faded: Color(0xFFE6E1D6),
    overtimeInner: Color(0xFFD89A6A),
    overtimeOuter: Color(0xFFC98455),
  );

  static const SpiralColors dark = SpiralColors(
    inner: Color(0xFF8FBFAF),
    outer: Color(0xFFE0C089),
    faded: Color(0xFF20242A),
    overtimeInner: Color(0xFFE6B183),
    overtimeOuter: Color(0xFFD19065),
  );

  static SpiralColors of(BuildContext context) =>
      Theme.of(context).brightness == Brightness.dark ? dark : light;
}

/// Particle colours for the generative focus canvas: the picture that grows out
/// of finished blocks.
///
/// One hue per block length — a pale sage seed for the short blocks, a settled
/// sage leaf for the middle, a warm gold petal for 25 minutes and up — so the
/// piece records *how* the time was spent without ever drawing a failure. There
/// is no red in this class on purpose, and no empty-day colour: the canvas only
/// ever gains a grain.
class GardenColors {
  const GardenColors({
    required this.seed,
    required this.leaf,
    required this.gold,
    required this.halo,
    required this.loom,
  });

  /// A 5–14 minute block: the palest sage.
  final Color seed;

  /// A 15–24 minute block: a settled sage leaf.
  final Color leaf;

  /// A 25 minute and longer block: the warm gold petal.
  final Color gold;

  /// The light a long block blooms into.
  final Color halo;

  /// The two faint guide rings the piece is planted on.
  final Color loom;

  static const GardenColors light = GardenColors(
    seed: Color(0xFF9CC0B2),
    leaf: Color(0xFF5C8F80),
    gold: Color(0xFFC2A05F),
    halo: Color(0xFFE3C795),
    loom: Color(0xFFE9E5DA),
  );

  static const GardenColors dark = GardenColors(
    seed: Color(0xFF5E7F74),
    leaf: Color(0xFF8FBFAF),
    gold: Color(0xFFDFC08D),
    halo: Color(0xFF6B5B3E),
    loom: Color(0xFF23262B),
  );

  static GardenColors of(BuildContext context) =>
      Theme.of(context).brightness == Brightness.dark ? dark : light;
}
