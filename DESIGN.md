# DESIGN.md — ADHD Timer: Visual Focus

> A design system for one job: let a person with ADHD start focusing in one tap,
> and never make them feel behind. Everything here is quiet, warm, and editorial;
> the only element allowed to be colourful is the Fibonacci spiral that shows
> time disappearing.

**Design lineage:** *Things 3* (calm whitespace, hairline minimalism, editorial
titles) × *Headspace* (warm paper tones, organic softness, friendly voice)
× 2026 indie/iOS flagship chrome (floating dock, inset segmented capsules, bento
summary cards).

**Status:** v4 — token-locked. Every number in this document exists once, in
`lib/common/tokens.dart`. Screen code contains no colour literal and no radius
literal (see §11).

---

## 1. Visual Theme & Atmosphere

The app is a sheet of warm paper with a sunflower on it.

- **One token layer, no exceptions.** Spacing, radii, stroke weight, colour and
  type all come from `lib/common/tokens.dart` (`AppSpace`, `AppRadius`,
  `AppStroke`, `AppPalette`, `AppText`). A screen may not write `Color(0x…)` or
  `BorderRadius.circular(…)`; it asks a widget in `lib/widgets/**`, which asks
  the token. That is what makes three screens read as one product.
- **One radius family.** Every interactive surface — primary button, sound
  capsule, preset track, active segment, icon button, dock capsule, heatmap bar —
  lives between **14 and 16 px**. Only the dock shell is 20, and only circles
  (switch track, knobs, dots) are fully round. There is no 18-vs-20-vs-pill
  mixture left anywhere.
- **Quiet chrome, loud moment.** Navigation, presets, toggles and rows are built
  from hairline borders and paper fills that recede to near-invisibility. The
  Fibonacci phyllotaxis disk is the single colour owner of every screen.
- **One point colour.** Active means sage: the dock capsule, the switch, the
  heatmap fill, the today dot, the sound icon, the spiral. Everything else is
  ink, hairline or paper.
- **One header, three screens.** `AppPageHeader` puts the eyebrow, title and
  subtitle on the same pixel on Timer, History and Settings.
- **Light is the material.** Depth comes from 1 px hairlines and paper-tone
  fills, not from drop shadows. Shadows exist only where a surface genuinely
  floats (active segment, dock, dialog) and never exceed 4 % alpha.
- **Warm, never clinical.** No pure black text on pure white, no cool greys, no
  red. Even the overtime state is amber — extra time is not an error.
- **No-shame voice.** Copy is short, lower-case-ish, first-person-friendly:
  *"Tap start. That is the whole setup."* Never "You failed", "streak broken",
  "missed", or an exclamation mark.

**Mood words:** paper, sage, obsidian, breathable, hairline, sunlit, unhurried.

---

## 2. Color Palette & Roles

### 2.1 Core tokens (`AppPalette`)

| Token | Light | Dark (OLED) | Role |
| --- | --- | --- | --- |
| `canvas` | `#F7F5F0` Warm Paper | `#0B0C0E` Deep Obsidian | App background, behind every screen |
| `surface` | `#FFFFFF` | `#141519` | Cards, raised rows, the active segment, the dock's fill base |
| `sunken` | `#EDEAE1` | `#1C1E22` | Track of segmented controls, switch off-state, empty heatmap bar |
| `activeFill` | `#DCE9E3` | `#1D2B26` | **The tinted surface of an active item** (dock capsule). A token, not an alpha, so "active" looks identical everywhere |
| `hairline` | `#E7E3DA` | `#26282D` | The 1 px border around every card, capsule and the dock |
| `divider` | `#EFECE5` | `#1F2126` | The 1 px separator *inside* cards and lists |
| `ink` | `#18181B` | `#F4F1EA` | Primary text, icons, the outlined CTA's edge |
| `inkMuted` | `#6B6B70` | `#A5A29A` | Secondary text, inactive segment labels, header eyebrows |
| `inkFaint` | `#9A968C` | `#6E6C68` | Group eyebrows, captions, metadata, inactive dock glyphs |
| `sage` | `#4A7C6F` Sage Focus | `#8FBFAF` | The one accent: active state, collected data, "now" |
| `amber` | `#D49B4B` Warm Amber | `#E4B678` | Overtime, warm half of the spiral, unfinished blocks |
| `ctaBg` | `#18181B` Ink Charcoal | `#F4F1EA` | Primary action surface (solid variant) |
| `ctaLabel` | `#FCFAF4` | `#16171A` | Primary action label (solid variant) |
| `shadow` | `rgba(28,28,30,0.04)` | `rgba(0,0,0,0.40)` | The only shadow colour used |
| `dockFill` | `rgba(255,255,255,0.78)` | `rgba(20,21,25,0.80)` | The dock's translucent fill, over its blur |

### 2.2 Role rules

- **Ink is for structure, sage is for meaning.** Sage is never decoration: it is
  "this is active / this is collected / this is now".
- **Active states are one token.** Dock capsule `activeFill`, switch track
  `sage`, heatmap fill `sage` 28–100 %, today dot `sage`, sound icon `sage`. No
  active state may invent a grey.
- **Amber carries overtime and unfinished blocks.** Never warnings, errors or
  badges.
- **No red, no green-success, no blue links.** Errors are ink on paper in plain
  words.
- **Alpha ramp** for sage marks: `10 %` wash (soft fills), `28 %` mid (a low
  heatmap day), `100 %` full (dots, today marker). Never stack two sage alphas.
- **The spiral ramp** is its own gradient and must not be reused elsewhere:
  | | Inner | Outer | Spent dot | Overtime in / out |
  | --- | --- | --- | --- | --- |
  | Light | `#5C8F80` | `#C9A063` | `#E6E1D6` | `#D89A6A` / `#C98455` |
  | Dark | `#8FBFAF` | `#E0C089` | `#20242A` | `#E6B183` / `#D19065` |

### 2.3 Contrast

- `ink` on `canvas`: 15.8:1 · `inkMuted` on `canvas`: 5.2:1 · `inkFaint` on
  `canvas`: 2.9:1 (decorative/large-caption only) · `ctaLabel` on `ctaBg`: 16:1.
- In dark mode the same ratios hold because `ink`/`canvas` swap ends of the same
  warm-neutral ramp; `sage` is lifted to `#8FBFAF` so it stays readable on
  `#0B0C0E` (8.6:1).

---

## 3. Typography Rules

**Family.** Platform default sans: SF Pro on iOS, Roboto on Android/Linux. No
display face is bundled — the system grotesque *is* the brand. Weights used:
300, 400, 500, 600, 700 only.

| Token | Size / line | Weight | Tracking | Case | Where |
| --- | --- | --- | --- | --- | --- |
| `AppText.clock` | 64 / 1.00 | 300 | −1.5 | tabular | `10:00` inside the disk |
| `AppText.screenTitle` | 28 / 1.15 | 700 | −0.6 | sentence | `Right now`, `Your focus`, `Settings` |
| `AppText.fieldValue` | 22 / 1.10 | 400 | — | tabular | Custom-length input in the dialog |
| `AppText.dialogTitle` | 17 / 1.30 | 600 | — | sentence | `Clear history?` |
| `AppText.sectionTitle` | 15 / 1.25 | 600 | −0.2 | sentence | `Last 7 days`, `Recent blocks` |
| `AppText.button` | 15 / 1.00 | 600 | — | sentence | `Start focus`, `Pause` |
| `AppText.cardValue` | 34 / 1.05 | 400 | −1.2 | tabular | Bento values `60`, `300` |
| `AppText.rowTitle` | 13.5 / 1.30 | 500 | 0 | sentence | `Gentle haptics`, `25 min focus` |
| `AppText.segment` | 13 / 1.00 | 600 / 500 | 0 | numeric | `10m`, `System` |
| `AppText.body` | 12.5 / 1.45 | 400 | 0 | sentence | Subcopy, dialog body |
| `AppText.unit` | 12 / 1.10 | 400 | 0 | lower | `min` beside a value |
| `AppText.hint` | 11.5 / 1.35 | 400 | 0 | sentence | Line under the disk, dock labels |
| `AppText.meta` | 11 / 1.35 | 400 | 0 | sentence | `12/15 · 15:05`, `25m plan` |
| `AppText.footnote` | 10.5 / 1.30 | 400 | 0 | sentence | Bento footer, weekday, heatmap value |
| `AppText.eyebrow` | 10 / 1.00 | 600 | +1.8 | UPPER | `TIMER`, `PREFERENCES`, header trailing |
| `AppText.diskCaption` | 10 / 1.00 | 600 | +2.6 | UPPER | `25 MIN FOCUS` |
| `AppText.metaLine` | 10 / 1.00 | 600 | +1.4 | UPPER | `ELAPSED 00:00 · 233 DOTS` |

Rules:

- **Numbers are tabular and light.** Any numeral that changes uses
  `FontFeature.tabularFigures()` (or `AppText.tabular(base)`) and weight ≤ 400,
  so the layout never shifts and the number reads like a fine watch.
- **Units are thin and small.** A value is set in ink at 34/64, its unit (`min`,
  `m`) sits beside it at 12/10.5 in `inkMuted`, never bold, never uppercase.
- **Tracking is negative on display sizes, positive only on eyebrows.**
- **Two-line maximum.** Titles are one line; subcopy is one line at 390 px. If it
  does not fit, the copy is rewritten — never shrunk or wrapped to three lines.
- **Sentence case everywhere** except eyebrows and the disk caption.
- **No size is invented in a screen.** If a new size is needed, it becomes a
  token in `AppText`.

---

## 4. Component Stylings

### 4.1 Page header (`AppPageHeader`) — identical on all three screens

- Position: page padding left `AppSpace.page` (22), top `AppSpace.lg` (16), on
  every screen and every tab; measured by a test to land on the same pixel.
- Eyebrow row: `AppText.eyebrow` token in `inkMuted`, uppercase (`TIMER`,
  `HISTORY`, `PREFERENCES`); optional `trailing` value right-aligned on the same
  line (`60 MIN TODAY`), also eyebrow style.
- 8 px (`AppSpace.sm`) below: title `AppText.screenTitle` (28/700/−0.6) in
  `ink`, one line, ellipsis.
- 4 px (`AppSpace.xs`) below: subtitle `AppText.body` in `inkMuted`, one line.
- 16 px (`AppSpace.lg`) below the header sits the first block of the page.
- The timer screen uses the same header; its subtitle and trailing carry the
  day's context, so no extra "top line" exists.

### 4.2 Floating dock (primary navigation)

- Shell: `BackdropFilter` blur σ24, `dockFill`, 1 px `hairline`, radius
  **`AppRadius.dock` (20)**, shadow `rgba(28,28,30,0.10) blur 30 y+10 spread −6`
  (dark `rgba(0,0,0,0.45)`).
- Geometry: 4 px inner padding (`AppSpace.xs`), floats 14 px above the safe-area
  bottom, horizontally centred — never full-bleed, never attached to the edge.
  Inner capsule radius is **16 (`AppRadius.card`)**, so 20 − 4 = 16 stays
  concentric.
- Items: three only (`Timer`, `History`, `Settings`); icon 20 + label
  `AppText.hint` 600 with 4 px gap, stacked. Item padding 16 × 8.
- **Active:** `activeFill` capsule, `sage` glyph, `ink` label.
- Inactive: transparent capsule, `inkFaint` icon, `inkMuted` label. 220 ms
  `easeOutCubic`.
- Content scrolls behind the dock (`extendBody`); every screen reserves
  `AppSpace.dockReserve` (96) bottom padding.

### 4.3 Inset segmented capsule (presets, theme)

- Row: `[ track ][ 8 ][ + ]`; the `+` is 44 × 44, `AppRadius.control`, `surface`
  fill, 1 px `hairline`, `ink` glyph 18 — a control, never a filled accent.
- Track: height 44, radius **14 (`AppRadius.control`)**, `sunken` fill, 4 px
  inner padding, no border.
- Cell: equal width `max(54, available / count)`, height 36, radius
  **10 (`AppRadius.inner`)** — concentric with the track at any height.
- Label `AppText.segment` 600 active / 500 inactive; `15` + thin `m` at
  `AppText.footnote`, 1 px apart, baseline aligned.
- **Active cell:** `surface` + shadow `rgba(28,28,30,0.06) blur 6 y+1`, label
  `ink`. 180 ms `easeOutCubic`. No sage fill: the segment is a surface, not a
  state colour.
- Overflow scrolls horizontally *inside* the track's radius; `+` never scrolls.

### 4.4 Focus disk & readout

- Disk: square, `min(width − 44, 346)` on phones, max 420 on tablets.
  233 phyllotaxis dots between 58 % and 100 % of the radius; the lit wedge starts
  at twelve o'clock and gives way clockwise.
- Readout: `AppText.clock` in `ink`, 12 px below it `AppText.diskCaption` in
  `inkFaint` (`25 MIN FOCUS` / `PAUSED · 25 MIN` / `OVERTIME`).
- The disk is never framed in a card, ring or circle border. It sits directly on
  the canvas with at least 24 px of empty paper on every side.

### 4.5 Meta line, hint, sound capsule

- **Meta line** under the disk, centred: `ELAPSED 00:00 · 233 / 233 DOTS`
  (`AppText.metaLine`, `inkFaint`, middot separator).
- **Hint line**: `AppText.hint`, `inkMuted`, centred, one line, 8 px under the
  meta.
- **Sound capsule**: `HairlineSurface`, height 36, radius **14**, `surface`,
  1 px `hairline`, 16 px horizontal padding, no shadow. Speaker glyph 15
  (`sage` when on, `inkFaint` when off), 8 px gap, sound label `body` 500 in
  `ink`, 12 px gap, four 3 px dots — active `sage`, others `hairline`. Tapping
  cycles Silence → Brown → Rain → Campfire. No switch, no dropdown, no panel.

### 4.6 Primary action

- **One colour family, two emphases.**
  - `solid` (`Start focus`, `Keep going`, `Another round`): `ctaBg` fill,
    `ctaLabel` label, shadow.
  - `outlined` (`Pause`, a block already in flight): `surface` fill, 1 px `ink`
    edge, `ink` label, no shadow.
  - Geometry is identical in both: full content width, height 54, radius **14**,
  `AppText.button` 15/600, icon 18 with 8 px gap, press = 0.98 scale over 120 ms.
- The fill never swaps to a different colour between states; the button means the
  same thing whether it starts or holds a block.
- **Secondary text action**: 12.5/500 `inkMuted` centred, 38 px tall hit area, no
  border, no fill (`Take a breath`, `Stop here`). Disabled drops to 40 % alpha;
  it is never hidden, so the escape route is always visible.

### 4.7 Bento summary card (History)

- `HairlineCard`: `surface`, radius **16 (`AppRadius.card`)**, 1 px `hairline`,
  padding 16, shadow `rgba(28,28,30,0.04) blur 10 y+2`.
- Layout: two equal tiles, 12 px gutter — "Today" (with a 4 px sage dot before the
  block count) and "This week" (`best Sun · 75 min`).
- Anatomy: eyebrow (10/600/+1.8 `inkFaint`) → 12 → value (`cardValue`) with thin
  unit → 12 → footer `footnote` in `inkFaint`.
- Never a gradient, never a tinted background, never an icon in a coloured circle.

### 4.8 Seven-day heatmap

- Column per day, 4 px gutters: minutes `footnote` `inkFaint` (blank when 0) → 4
  → bar → 8 → weekday `footnote` (`ink` 600 for today, `inkFaint` otherwise) → 4
  → 3 px `sage` dot (today only; other days reserve the space).
- Bar: width = column, height 6–76 px proportional to the week's best, radius
  **`min(AppRadius.control, height / 2)`** — the same squircle family as every
  control, so even the shortest stub reads as a rounded mark.
- Fill `sage` at `28 % + 72 % × ratio`; an empty day is a 6 px `sunken` bar, never
  a red or grey "miss". No gridlines, no axis, no legend.

### 4.9 List rows (Recent blocks)

- Row height 58, no card: rows sit on `canvas`, separated by 1 px `divider`
  inset 16 px from the left, never after the last row.
- Leading: a 6 px dot — `sage` for completed, `amber` for unfinished.
- Title `rowTitle` in `ink`; meta `meta` in `inkFaint`
  (`12/15 · 15:05 · +02:40 over`); trailing `footnote` in `inkFaint`
  (`25m plan`).
- The whole row is not tappable (nothing to open); no ripple, no chevron.

### 4.10 Inset group card (Settings)

- One `HairlineCard` (radius 16) per section, 4 px vertical padding, 16 px
  horizontal, 1 px `divider` between rows (inset 0).
- Section eyebrow sits *outside* the card, 8 px above it: `eyebrow` in
  `inkFaint`; sections are 24 px (`AppSpace.xl`) apart.
- Row: 12 px vertical padding, title `rowTitle` in `ink`, subtitle `meta` in
  `inkFaint` (max one line), trailing control 16 px from the right edge.
- **Quiet switch**: 46 × 28 track, radius `AppRadius.full`, `sunken` + 1 px
  `hairline` when off, `sage` when on; 22 px `surface` knob with a 3 px shadow;
  200 ms `easeInOut`.
- **Theme segment**: the same `InsetSegmented` as the presets — same height,
  same 14/10 radii, three cells (`System` / `Light` / `OLED`).
- Destructive row (`Clear focus history`) keeps `ink` text — not red — with a
  16 px `inkFaint` trailing icon, and always confirms in a dialog.

### 4.11 Dialogs

- `surface` fill, radius **16 (`AppRadius.card`)**, 1 px `hairline`, no elevation
  shadow beyond `rgba(28,28,30,0.12) blur 40`.
- Title `AppText.dialogTitle`; body `body` in `inkMuted`; actions are text
  buttons 13/600, the confirm one in `sage`, cancel in `inkFaint`.
  Scrim `rgba(11,12,14,0.32)`.
- The custom-length field: `fieldValue` (22, tabular) on a single hairline
  underline, `sage` at 1.4 px when focused.

---

## 5. Layout Principles

- **Spacing tokens only** (`AppSpace`): `xs 4` · `sm 8` · `md 12` · `lg 16` ·
  `xl 24` · `xxl 32`, plus two layout constants: `page 22` (phone gutter) and
  `pageWide 32` (tablet gutter), and `dockReserve 96`.
- **Header rhythm, every screen**: 16 top → eyebrow 10 → 8 → title 28 → 4 →
  subtitle → 16 → first block.
- **Section rhythm**: 24 between sections, 8 between a group eyebrow and its
  card, 12 inside a card between siblings.
- **One strong axis.** Every screen is a single left-aligned column of blocks; the
  timer screen's disk and controls are the only centred elements.
- **Breath before density.** Minimum 24 px between the disk and anything else;
  24 px between history sections. When in doubt, delete an element rather than
  tighten a gap.
- **Timer rhythm**: header → 16 → preset track 44 → flexible → disk → flexible →
  meta → 8 → hint → flexible → sound 36 → 12 → CTA 54 → 4 → text action 38 →
  dock reserve 96. Flexible gaps absorb height, so 390 × 844 never scrolls and
  never overflows.
- **Widths**: content max 520 on tablets (single column), 640 for the two-column
  tablet timer (disk left 5 : controls right 4, 36 px gutter).

---

## 6. Depth & Elevation

| Level | Use | Light | Dark |
| --- | --- | --- | --- |
| 0 | Canvas | — | — |
| 1 | Card / inset group | 1 px `#E7E3DA`, shadow `rgba(28,28,30,.04) blur 10 y+2` | 1 px `#26282D`, no shadow |
| 2 | Active segment, sound capsule | `#FFFFFF` + `rgba(28,28,30,.06) blur 6 y+1` | `#141519` + 1 px `#26282D` |
| 3 | Floating dock | blur 24 + `rgba(28,28,30,.10) blur 30 y+10` | blur 24 + `rgba(0,0,0,.45)` |
| 4 | Dialog | scrim + `rgba(28,28,30,.12) blur 40` | scrim + `rgba(0,0,0,.55)` |

Rules: elevation is expressed by **border first, shadow second**; no surface uses
both a strong shadow and a coloured fill; no shadow is darker than 12 % alpha.

---

## 7. Do's and Don'ts

**Do**

- Do reach for a token: `AppSpace`, `AppRadius`, `AppStroke`, `AppPalette`,
  `AppText`.
- Do let the spiral be the only saturated thing on a screen.
- Do use one hairline (1 px, `#E7E3DA` / `#26282D`) for every edge.
- Do keep numerals tabular, light and baseline-aligned with their unit.
- Do write copy in the app's voice: short, warm, no blame, no exclamation.
- Do keep the escape hatch (`Take a breath`) always visible on the timer screen.
- Do reserve 96 px at the bottom of every scroll view for the dock.
- Do treat 390 × 844 as the reference canvas and verify 360 × 640 still fits
  without overflow.
- Do start every page with `AppPageHeader`.

**Don't**

- Don't write `Color(0x…)`, `BorderRadius.circular(…)`, `Colors.*` or a raw
  `fontSize` in `lib/screens/**`. If a screen needs a new look, add a token or a
  widget.
- Don't mix radii: controls are 14, cards 16, the dock shell 20, circles `full`.
  18, 20, 24, 27 and 34 no longer exist as control radii.
- Don't flip the primary button to another colour between states.
- Don't use Material defaults: `NavigationBar`, `Switch`, `ChoiceChip`, filled
  `AppBar`, or `ListTile` with leading icon boxes.
- Don't add a second accent colour, gradients in chrome, or tinted "insight"
  cards.
- Don't put the disk inside a card, ring, shadow or circle border.
- Don't use red for anything; don't use green to celebrate.
- Don't show streaks, broken-day markers, or "0 minutes" as a failure.
- Don't bold units, uppercase values, or centre-align long copy.
- Don't animate layout size for feedback (scale/opacity/fill only, ≤ 220 ms).
- Don't use emoji or icons as decoration; every icon must be a control.

---

## 8. Responsive Behavior

- **Breakpoints**: phone `< 650`, tablet `650–1099`, desktop `≥ 1100`
  (`ResponsiveLayout`).
- **Phone (reference 390 × 844)**: single column, page padding 22, disk 346,
  dock floating at the bottom, everything above the fold.
- **Small phone (360 × 640)**: identical order; the disk shrinks to
  `min(width − 44, 346)` and the column scrolls rather than compressing gaps
  below 8 px. The preset track scrolls horizontally inside its capsule.
- **Tablet (650–1099)**: timer becomes two columns — disk (5) left, header /
  presets / sound / CTA / today card (4) right, 36 px gutter, page padding 32.
  History and Settings keep one column at max 520 px, centred.
- **Desktop (≥ 1100)**: same as tablet with a 640 px content cap; no separate
  layout is invented.
- **Dark mode**: driven by `ThemeMode.system|light|dark`; dark is a true-OLED
  `#0B0C0E` canvas, not a dimmed light theme. Hairlines carry the structure that
  shadows carry in light mode.
- **Text scaling**: layout tolerates `textScaler` up to 1.2; above that the
  screens scroll. No control is smaller than a 36 × 36 hit area, and the primary
  pill is 54 tall at every size.

---

## 9. Motion

- Durations: 120 ms (press), 180–220 ms (segment/dock/toggle), 340 ms (disk
  tween), 3 s (snackbar).
- Curves: `easeOutCubic` for enters, `easeInOut` for state swaps, `linear` only
  for the disk's progress tween.
- Animate colour, opacity and scale. Never animate the height of a page block.
- The disk's 340 ms linear tween is the only motion that runs continuously; it
  exists so a 10 fps state update still reads as time moving.

---

## 10. Implementation Map

| Token / component | Where |
| --- | --- |
| `AppSpace`, `AppRadius`, `AppStroke` | `lib/common/tokens.dart` |
| `AppPalette`, `AppText`, `SpiralColors` | `lib/common/tokens.dart` |
| `ThemeData` assembly (tokens only) | `lib/common/theme.dart` |
| Page header | `lib/widgets/app_page_header.dart` |
| Floating dock | `lib/widgets/floating_dock.dart` |
| Inset segmented capsule | `lib/widgets/inset_segmented.dart` |
| Quiet switch | `lib/widgets/quiet_switch.dart` |
| Primary pill / text action | `lib/widgets/primary_pill.dart` |
| Card, surface, divider, eyebrow | `lib/widgets/hairline_card.dart` |
| Dot, icon button, heatmap bar | `lib/widgets/atoms.dart` |
| Disk painting | `lib/widgets/visual_disk_painter.dart` |
| Screens | `lib/screens/timer`, `lib/screens/history`, `lib/screens/settings` |

---

## 11. Token Lock

The design system is enforced, not suggested.

1. **Single source.** Every colour, radius, stroke, gap and type size is declared
   once in `lib/common/tokens.dart`. `lib/common/theme.dart` only assembles
   `ThemeData` from those tokens.
2. **Screens are token-free zones.** `lib/screens/**` may not contain
   `Color(0x`, `BorderRadius.circular`, `Colors.` or an ad-hoc `fontSize`.
   Surfaces come from `HairlineCard` / `HairlineSurface`, shapes from
   `AppDot` / `BentoBar` / `SquircleIconButton`, radii from `AppRadius`.
3. **Verified two ways.**
   ```bash
   grep -rn "Color(0x\|BorderRadius.circular" lib/screens/   # → no output
   flutter test test/app_test.dart                            # → all pass
   ```
   `test/app_test.dart` contains a `design tokens` group that fails if any file
   under `lib/screens/` writes a raw colour or radius, and a widget test that
   fails if Timer, History and Settings do not put their title on the same pixel.
4. **Changing the system** means changing `tokens.dart` and this document
   together — never a one-off number in a screen.
