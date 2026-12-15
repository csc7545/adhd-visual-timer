# DESIGN.md — ADHD Timer: Visual Focus

> A design system for one job: let a person with ADHD start focusing in one tap,
> and never make them feel behind. Everything here is quiet, warm, and editorial;
> the only element allowed to be colourful is the Fibonacci spiral that shows
> time disappearing.

**Design lineage:** *Things 3* (calm whitespace, hairline minimalism, editorial
titles) × *Headspace* (warm paper tones, organic softness, friendly voice)
× 2026 indie/iOS flagship chrome (floating pill dock, inset segmented capsules,
bento summary cards).

---

## 1. Visual Theme & Atmosphere

The app is a sheet of warm paper with a sunflower on it.

- **Quiet chrome, loud moment.** Navigation, presets, toggles and rows are built
  from hairline borders and paper fills that recede to near-invisibility. The
  Fibonacci phyllotaxis disk is the single colour owner of every screen; if a
  control competes with it, the control loses.
- **Editorial, not dashboard.** Screen headers are large, tight-tracked serif-less
  titles with a one-line aside underneath — the tone of a well-set magazine page,
  not a settings console.
- **Soft geometry.** Radii are generous and consistent (pill for actions, 20 for
  cards, 12 for data marks). Nothing has a hard 0-radius corner except dividers.
- **Light is the material.** Depth comes from 1px hairlines and paper-tone fills,
  not from drop shadows. Shadows exist only where a surface genuinely floats
  (active segment, dock, dialog) and never exceed 4% alpha.
- **Warm, never clinical.** No pure black text on pure white, no cool greys, no
  red. Even the overtime state is amber — extra time is not an error.
- **No-shame voice.** Copy is short, lower-case-ish, first-person-friendly:
  *"Tap start. That is the whole setup."* Never "You failed", "streak broken",
  "missed", or an exclamation mark.

**Mood words:** paper, sage, obsidian, breathable, hairline, sunlit, unhurried.

---

## 2. Color Palette & Roles

### 2.1 Core tokens

| Token | Light | Dark (OLED) | Role |
| --- | --- | --- | --- |
| `canvas` | `#F7F5F0` Warm Paper | `#0B0C0E` Deep Obsidian | App background, behind every screen |
| `surface` | `#FFFFFF` | `#141519` | Cards, raised rows, active segment, dock fill base |
| `sunken` | `#EDEAE1` | `#1C1E22` | Track of segmented controls, switch off-state, empty heatmap bar |
| `hairline` | `#E7E3DA` | `#26282D` | 1px borders around every card, capsule and the dock |
| `divider` | `#EFECE5` | `#1F2126` | 1px separators *inside* cards and lists |
| `ink` | `#18181B` | `#F4F1EA` | Primary text, icons, active labels |
| `inkMuted` | `#6B6B70` | `#A5A29A` | Secondary text, inactive segment labels |
| `inkFaint` | `#9A968C` | `#6E6C68` | Eyebrows, captions, metadata |
| `sage` | `#4A7C6F` Sage Focus | `#8FBFAF` | The one accent: focus state, data marks, dots |
| `amber` | `#D49B4B` Warm Amber | `#E4B678` | Overtime, warm half of the spiral, non-completed blocks |
| `ctaBg` | `#18181B` Ink Charcoal | `#F4F1EA` | Primary action pill background |
| `ctaLabel` | `#FCFAF4` | `#16171A` | Primary action pill label |
| `shadow` | `rgba(28,28,30,0.04)` | `rgba(0,0,0,0.40)` | The only shadow colour used |

### 2.2 Role rules

- **Ink is for structure, sage is for meaning.** Do not use sage for decoration;
  it marks "this is active / this is collected / this is now". If a screen has no
  focus state and no data, sage appears only as the spiral.
- **Amber carries overtime and unfinished blocks.** It is never used for
  warnings, errors, or badges.
- **No red, no green-success, no blue links.** Errors are ink on paper with plain
  words; the only exception is Material's own text-field error state in the
  custom-length dialog, which is styled to `amber`-free ink.
- **Alpha ramp** for sage marks: `10%` wash (active dock segment, soft chip fill),
  `28%` mid (heatmap low day), `100%` full (dots, today marker). Never stack two
  sage alphas on top of each other.
- **The spiral ramp** is its own gradient and must not be re-used elsewhere:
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

| Style | Size / line | Weight | Tracking | Case | Where |
| --- | --- | --- | --- | --- | --- |
| Clock display | 64 / 1.00 | 300 | −1.5 | tabular | `25:00` inside the disk |
| Screen title | 28 / 1.15 | 700 | −0.6 | sentence | `Your focus`, `Settings` |
| Section title | 15 / 1.25 | 600 | −0.2 | sentence | `Last 7 days`, `Recent blocks` |
| Card number | 34 / 1.05 | 400 | −1.2 | tabular | Bento values `60`, `300` |
| Row title | 13.5 / 1.3 | 500 | 0 | sentence | `Gentle haptics`, `25 min focus` |
| Body / aside | 12.5 / 1.45 | 400 | 0 | sentence | Screen subcopy |
| Meta | 11 / 1.35 | 400 | 0 | sentence | `12/15 · 15:05`, `25m plan` |
| Segment label | 13 / 1.0 | 600 (active) / 500 | 0 | numeric | `10m`, `25m` |
| Eyebrow | 10 / 1.0 | 600 | +1.8 | UPPER | `TODAY`, `APPEARANCE` |
| Disk caption | 10 / 1.0 | 600 | +2.6 | UPPER | `25 MIN FOCUS` |

Rules:

- **Numbers are tabular and light.** Any numeral that changes (`clock`, totals,
  heatmap values) uses `FontFeature.tabularFigures()` and weight ≤ 400, so the
  layout never shifts and the number reads like a fine watch, not a scoreboard.
- **Units are thin and small.** A value is set in ink at 34/64, its unit (`min`,
  `m`) sits beside it at 12/10 in `inkMuted`, never bold, never uppercase.
- **Tracking is negative on display sizes, positive only on eyebrows.**
  (-1.5 at 64, −0.6 at 28, +1.8 at 10.)
- **Two-line maximum.** Titles are one line; subcopy is one line at 390 px. If it
  does not fit, the copy is rewritten — never shrunk below 11 px or wrapped to
  three lines.
- **Sentence case everywhere** except eyebrows and the disk caption.

---

## 4. Component Stylings

### 4.1 Floating pill dock (primary navigation)

- Container: `BackdropFilter` blur σ24 over a `surface` fill at 78% alpha, 1px
  `hairline` border, fully rounded (radius 34), outer shadow
  `rgba(28,28,30,0.10) blur 30 y+10 spread −6` (light) / `rgba(0,0,0,0.45)` (dark).
- Geometry: height 62, horizontal padding 8, floats 14 px above the safe-area
  bottom, horizontally centered — never full-bleed, never attached to the edge.
- Items: three only (`Timer`, `History`, `Settings`); icon 20 + label 11.5/600
  with 4 px gap, stacked. Padding 14 × 9 per item.
- **Active state:** a capsule inside the dock — `sage` at 10% (light) / 16% (dark),
  radius 26, label and icon in `ink`. Inactive: transparent, `inkFaint` icon,
  `inkMuted` label. Transition 220 ms `easeOutCubic`; the capsule animates its
  own fill, not its size.
- Content scrolls behind the dock (`extendBody`), so every screen reserves
  `96 + safe-area` bottom padding.

### 4.2 Inset segmented capsule (presets)

- Row: `[ track ][ 8 ][ + ]`.
- Track: height 44, radius 22, `sunken` fill, 4 px inner padding, no border.
- Segments: equal width, computed `max(54, available / count)`, height 36,
  radius 18, label `13/600` when active and `13/500` when not.
- **Active segment:** `surface` pill + shadow `rgba(28,28,30,0.06) blur 6 y+1`,
  label `ink`; inactive: no fill, label `inkMuted`. 180 ms `easeOutCubic`.
- Value + unit: `25` then a thin `m` at 10.5/500 `inkMuted`, 1 px apart, baseline
  aligned.
- Overflow: the track scrolls horizontally *inside* its own radius; the `+`
  button never scrolls.
- `+` button: 36 × 36 circle, `surface` fill, 1px `hairline`, `ink` icon 18,
  opens the custom-length dialog. No filled background, no accent colour.

### 4.3 Focus disk & readout

- Disk: square, `min(width − 44, 346)` on phones, max 420 on tablets.
  233 phyllotaxis dots between 58% and 100% of the radius; lit wedge starts at
  twelve o'clock and gives way clockwise.
- Readout: clock `64/300/tabular/−1.5` in `ink`, 10 px below it the caption
  `10/600/+2.6` in `inkFaint` (`25 MIN FOCUS` / `PAUSED · 25 MIN` / `OVERTIME`).
- The disk is never framed in a card, ring or circle border. It sits directly on
  the canvas with at least 28 px of empty paper on every side.

### 4.4 Meta line, hint, sound pill

- **Meta line** under the disk, centered: `ELAPSED 00:00 · 233 DOTS LEFT`
  (10/600/+1.4, `inkFaint`, middot separator).
- **Hint line**: 11.5/400 `inkMuted`, centered, one line, directly under the meta.
- **Sound pill**: hairline capsule, height 34, radius 17, `surface` at 60% fill,
  1px `hairline`, no shadow. Contents: 15 px speaker icon (`inkMuted`), 8 px gap,
  current sound label `12/500 ink`, 10 px gap, then four 3 px position dots —
  active dot `sage`, others `hairline`. Tapping cycles
  Silence → Brown → Rain → Campfire. No switch, no dropdown, no panel.

### 4.5 Primary action

- **Pill button**: full content width, height 54, radius 27, `ctaBg` fill,
  `ctaLabel` label `15/600`, icon 18 with 8 px gap. Press: 0.98 scale + fill
  lightens 4% (`Ink` → `#2A2A2E`), 120 ms.
- Running state swaps to the *tonal* pill: `surface` fill, 1px `hairline`,
  `ink` label (`Pause`) — a running block should feel held, not launched.
- **Secondary text action**: 12.5/500 `inkFaint` centered, 38 px tall hit area,
  no border, no fill (`Take a breath`, `Stop here`). Disabled state drops to 40%
  alpha; it is never hidden, so the escape route is always visible.

### 4.6 Bento summary card (History)

- 1px `hairline` border, radius 20, `surface` fill, padding 16–18, shadow
  `rgba(28,28,30,0.04) blur 10 y+2`.
- Layout: a 3 : 2 row — one tall "Today" card on the left, two stacked mini cards
  ("This week", "Blocks") on the right, 10 px gutters.
- Card anatomy: eyebrow (10/600/+1.8 `inkFaint`) → 10 → value (34/400/−1.2
  tabular `ink`) with thin unit → optional 10.5 `inkFaint` footer.
- Never a gradient, never a tinted background, never an icon in a coloured circle.

### 4.7 Seven-day heatmap

- Column per day, 6 px gutters: minutes `10.5 inkFaint` (blank when 0) → 6 →
  bar → 8 → weekday `10.5` (`ink w600` for today, `inkFaint` otherwise) → 4 →
  3 px `sage` dot (only today; other days reserve the space).
- Bar: width = column, height 6–76 px proportional to the week's best, radius 12
  (squircle feel), fill `sage` at `28% + 72% × ratio`; an empty day is a 6 px
  `sunken` bar, never a red or grey "miss".
- No gridlines, no axis, no legend.

### 4.8 List rows (Recent blocks)

- Row height 56, no card: rows sit on `canvas` separated by 1px `divider`
  hairline inset 18 px from the left, never after the last row.
- Leading: a 6 px dot — `sage` for completed, `amber` for unfinished. No check
  icons, no avatars, no leading box.
- Title `13.5/500 ink`; meta `11 inkFaint` (`12/15 · 15:05 · +2:40 over`);
  trailing `10.5 inkFaint` (`25m plan`).
- The whole row is not tappable (nothing to open); no ripple, no chevron.

### 4.9 Inset group card (Settings)

- One card per section, `surface`, radius 18, 1px `hairline`, padding 16–18,
  10 px gutter between rows, 1px `divider` between rows (inset 0).
- Section eyebrow sits *outside* the card, 14 px above it: `10/600/+1.8 inkFaint`.
- Row: title `13.5/500 ink`, subtitle `11 inkFaint` (max one line), trailing
  control, 18 px from the right edge.
- **Quiet switch**: 46 × 28 track, radius 14, `sunken` + 1px `hairline` when off,
  `sage` when on; 22 px white knob with `rgba(28,28,30,0.10) blur 3` shadow;
  200 ms `easeInOut`. No Material `Switch`, no ripple.
- **Theme segment**: same inset capsule as presets but height 38, radius 12, three
  equal cells (`System` / `Light` / `OLED`), 11.5/600 labels.
- Destructive row (`Clear focus history`) keeps `ink` text — not red — with a
  16 px `inkFaint` trailing icon, and always confirms in a dialog.

### 4.10 Dialogs

- `surface` fill, radius 24, padding 22, no elevation shadow beyond
  `rgba(28,28,30,0.12) blur 40`, 1px `hairline` (dark mode only).
- Title 17/600 `ink`; body 12.5 `inkMuted`; actions are text buttons 13/600, the
  confirm one in `sage`, cancel in `inkFaint`. Scrim `rgba(11,12,14,0.32)`.

---

## 5. Layout Principles

- **4-point spacing scale**: 4 · 8 · 10 · 12 · 14 · 16 · 18 · 22 · 26 · 34.
  Horizontal page padding is **22** on phones, 32 on tablets; cards add their own
  16–18 inner padding.
- **One strong axis.** Every screen is a single left-aligned column of blocks; the
  timer screen's disk and controls are the only centred elements.
- **Breath before density.** Minimum 26 px between the disk and anything else;
  28 px between history sections; 18 px between a header and its first card. When
  in doubt, delete an element rather than tighten a gap.
- **Header rhythm** (History, Settings): eyebrow 10 → 6 → title 28 → 6 → subcopy
  12.5 → 22 → first card.
- **Timer rhythm**: preset track 44 → flexible → disk → 20 → meta → 8 → hint →
  flexible → sound 34 → 12 → CTA 54 → 6 → text action 38 → dock reserve 96.
  Flexible gaps absorb height so nothing ever needs to scroll on 390 × 844.
- **Widths**: content max 520 on tablets (single column), 640 for the two-column
  tablet timer (disk left 5 : controls right 4, 36 px gutter).

---

## 6. Depth & Elevation

| Level | Use | Light | Dark |
| --- | --- | --- | --- |
| 0 | Canvas | — | — |
| 1 | Card / inset group | 1px `#E7E3DA`, shadow `rgba(28,28,30,.04) blur 10 y+2` | 1px `#26282D`, no shadow |
| 2 | Active segment, sound pill | `#FFFFFF` + `rgba(28,28,30,.06) blur 6 y+1` | `#141519` + 1px `#26282D` |
| 3 | Floating dock | blur 24 + `rgba(28,28,30,.10) blur 30 y+10` | blur 24 + `rgba(0,0,0,.45)` |
| 4 | Dialog | scrim + `rgba(28,28,30,.12) blur 40` | scrim + `rgba(0,0,0,.55)` |

Rules: elevation is expressed by **border first, shadow second**; no surface uses
both a strong shadow and a coloured fill; no shadow is darker than 12% alpha.

---

## 7. Do's and Don'ts

**Do**

- Do let the spiral be the only saturated thing on a screen.
- Do use one hairline (1 physical px, `#E7E3DA` / `#26282D`) for every edge.
- Do keep numerals tabular, light and left/baseline-aligned with their unit.
- Do write copy in the app's voice: short, warm, no blame, no exclamation.
- Do keep the escape hatch (`Take a breath`) always visible on the timer screen.
- Do reserve 96 px at the bottom of every scroll view for the dock.
- Do treat 390 × 844 as the reference canvas and verify 360 × 640 still fits
  without overflow.

**Don't**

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
  below 12 px. Preset track scrolls horizontally inside its capsule.
- **Tablet (650–1099)**: timer becomes two columns — disk (5) left, presets /
  sound / CTA / today card (4) right, 36 px gutter, page padding 32. History and
  Settings keep one column at max 520 px, centred.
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
| Palette, type scale, theme | `lib/common/theme.dart` (`AppPalette`, `AppText`) |
| Floating pill dock | `lib/widgets/floating_dock.dart` |
| Inset segmented capsule | `lib/widgets/inset_segmented.dart` |
| Quiet switch | `lib/widgets/quiet_switch.dart` |
| Hairline card / dividers | `lib/widgets/hairline_card.dart` |
| Disk painting | `lib/widgets/visual_disk_painter.dart` |
| Screens | `lib/screens/timer`, `lib/screens/history`, `lib/screens/settings` |
