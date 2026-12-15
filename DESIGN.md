# DESIGN.md — ADHD Timer: Visual Focus

> A design system for one job: let a person with ADHD start focusing in one tap,
> and never make them feel behind. Everything here is quiet, warm, and editorial;
> the only element allowed to be colourful is the Fibonacci spiral that shows
> time disappearing.

**Design lineage:** *Things 3* (calm whitespace, hairline minimalism, editorial
titles) × *Headspace* (warm paper tones, organic softness, friendly voice)
× 2026 indie/iOS flagship chrome (floating dock, inset segmented capsules, bento
summary cards).

**Status:** v6 — token-locked, one-row control deck, silent body doubling and a
generative focus canvas. Every number in this document exists once, in
`lib/common/tokens.dart`. Screen code contains no colour literal, radius literal
or type size (see §11).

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
- **Company, not a crowd.** The timer carries one quiet line — `184 watching dots
  with you` — because starting a block alone is the hardest part. No avatars, no
  chat, no notification, no names: the same information a full waiting room gives
  you, minus everything that could demand an answer (§4.5).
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
- **The garden ramp** (`GardenColors`) is the second gradient family and belongs
  only to the generative canvas on History. It walks the same sage-to-gold line
  as the spiral, because a finished block and a block still owed are made of the
  same colours:
  | | Seed 5–14 min | Leaf 15–24 min | Gold 25 min + | Halo | Loom |
  | --- | --- | --- | --- | --- | --- |
  | Light | `#9CC0B2` | `#5C8F80` | `#C2A05F` | `#E3C795` | `#E9E5DA` |
  | Dark | `#5E7F74` | `#8FBFAF` | `#DFC08D` | `#6B5B3E` | `#23262B` |
  There is deliberately **no red, no grey failure and no empty-day colour** in
  it. A day without focus has no grain at all, so the palette never needs a
  colour that means "you missed" (§4.8).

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
  `AppSpace.dockReserve` (96) bottom padding, and the timer adds one `lg` (16) on
  top of it so its control deck floats above the dock.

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

### 4.5 Meta line, hint, and the control deck

- **Meta line** under the disk, centred: `ELAPSED 00:00 · 233 / 233 DOTS`
  (`AppText.metaLine`, `inkFaint`, middot separator).
- **Presence line** (silent body doubling), 4 px under the meta and centred: a
  **6 px dot** + one sentence, `184 watching dots with you` in `AppText.meta`
  (`lib/widgets/presence_line.dart`).
  - Idle: dot at `sage` 45 %, sentence `inkMuted` — present, not loud.
  - Running: dot full `sage`, sentence `sage` — you are one of the dots now, and
    the count includes this phone (`184 + 1 = 185`).
  - No names, no avatars, no faces, no unread badge, no tap target. The line is
    not interactive and never opens anything; its accessibility label is
    `Body doubling. 184 watching dots with you.`
  - The line keeps its 16 px slot while the number is being fetched, so the disk
    never shifts by a pixel when the room answers.
  - The number is **other people, 140–240 by the hour**, from `PresenceRepository`:
    a local, offline implementation ships in the app and a Worker/Supabase
    endpoint is a one-line swap at `presenceRepositoryProvider`. The count
    re-reads when the block starts, pauses or stops; there is no polling loop,
    no spinner and no error state — a missing number simply is not drawn.
- **Hint line**: `AppText.hint`, `inkMuted`, centred, one line, 4 px under the
  presence line.
- **Control deck** (`ControlDeck`, `lib/widgets/control_deck.dart`): the timer's
  entire control surface in **one 52 px row** — sound capsule · primary action ·
  reset square. Idle is two pieces; a block in flight is three. Every piece is
  52 tall, so the row reads as one shelf, not three stacked controls.
  - **Sound capsule** (left): fixed **104 px** slot, height **52**,
    `AppRadius.control`, `surface` fill, 1 px `hairline`, 12 px horizontal
    padding; glyph 16 (`sage` when a soundscape is on, `inkFaint` when off), 8 px
    gap, one word `body` 500 in `ink` / `inkMuted` — `Silence` · `Brown` ·
    `Rain` · `Fire` (`SoundOption.shortLabel`; the full name stays in the spoken
    label). Tapping cycles silence → brown → rain → fire. No switch, no dropdown,
    no position dots: the word is the state. The slot is fixed, not intrinsic, so
    cycling never moves the action beside it.
  - **Primary action** (middle): `Expanded` pill at deck height **52** —
    `Start focus` · `Pause` · `Resume` · `Another round` (§4.6).
  - **Reset square** (right): 52 × 52 `SquircleIconButton`, `refresh_rounded` 20,
    `tooltip: 'Take a breath'`; it exists only while a block is in flight
    (`!state.isIdle`) and settles in over 200 ms. Idle has nothing to reset, so
    the deck stays two pieces instead of holding an empty slot.
  - **Narrow decks (< 300 px** — a 320 px phone, a tablet's right column) drop the
    capsule's word for a 52 × 52 icon square so the action keeps room for
    `Another round`; the word remains in the accessibility label.
- Nothing is stacked under the deck: the old `Take a breath` text row and the
  full-width CTA it sat under are gone, and the ~116 px they took goes back to
  the paper around the spiral. The deck itself sits one `AppSpace.lg` above the
  dock reserve, so it floats over the paper instead of leaning on the dock.

### 4.6 Primary action

- **One colour family, two emphases.**
  - `solid` (`Start focus`, `Resume`, `Another round`): `ctaBg` fill,
    `ctaLabel` label, shadow.
  - `outlined` (`Pause`, a block already in flight): `surface` fill, 1 px `ink`
    edge, `ink` label, no shadow.
  - Geometry is identical in both: full content width, height **54** standing
    alone and **52** inside the control deck (§4.5), radius **14**,
    `AppText.button` 15/600, icon 18 with 8 px gap, press = 0.98 scale over
    120 ms. The label yields (one line, ellipsis) when a narrow deck squeezes the
    pill rather than overflowing the row.
- The fill never swaps to a different colour between states; the button means the
  same thing whether it starts or holds a block.
- **The escape hatch is the deck's reset square**, not a text row: `Take a breath`
  is its tooltip and its accessibility label. While a block is in flight the
  square is always there, so the way out is never hidden; in idle there is
  nothing to escape and the slot is not drawn at all.

### 4.7 Bento summary card (History)

- `HairlineCard`: `surface`, radius **16 (`AppRadius.card`)**, 1 px `hairline`,
  padding 16, shadow `rgba(28,28,30,0.04) blur 10 y+2`.
- Layout: two equal tiles, 12 px gutter — "Today" (with a 4 px sage dot before the
  block count) and "This week" (`best Sun · 75 min`).
- Anatomy: eyebrow (10/600/+1.8 `inkFaint`) → 12 → value (`cardValue`) with thin
  unit → 12 → footer `footnote` in `inkFaint`.
- Never a gradient, never a tinted background, never an icon in a coloured circle.

### 4.8 Generative focus canvas (History)

The hero of the History screen: every finished block, drawn as one growing
picture (`lib/widgets/focus_garden_painter.dart`).

- **Placement**: a `HairlineCard` directly under the two bento tiles, 16 px below
  them and 16 px above `Last 7 days`, so the tiles and the piece read as one
  collection block.
- **Anatomy**: `THIS MONTH'S PIECE` eyebrow (`inkFaint`) with `since Dec` on the
  right → 12 → canvas **168 px** tall, full card width → 12 → caption
  `12 sessions · 267 min woven` (`AppText.meta`, `inkFaint`). Card padding is
  16 horizontal, 12 vertical — tighter than a bento tile because the canvas
  needs the height more than the card needs the air.
- **The algorithm**: block *i* of *n* is placed at the **golden angle**
  (137.507…°; the same constant as the disk) at radius
  `√((i + 0.62) / n) · 0.97` of the outer radius — phyllotaxis, so the grains are
  spread evenly by area and the oldest sits near the centre. The piece therefore
  grows outward and a new block can only ever add to it.
  - **Size and light carry the length.** 1.8 → 4.9 px core by
    `minutes / 45`; a 5–14 minute block is a pale sage seed with 4 petals, a
    15–24 minute block a settled sage leaf, and 25 minutes and up blooms into
    warm gold with a soft halo and up to 9 petals.
  - **The loom**: three hairline rings at 34 / 67 / 100 % plus a watermark
    phyllotaxis of 89 unplanted seeds at 47 % alpha, so the paper itself is made
    of the same angle. No frame, no gradient sky, no vignette.
- **Nothing negative can be drawn.** Only completed blocks become grains: a
  block that was reset, a day off and an empty week leave no mark, no gap and no
  red glyph. A 4-minute block just is not there.
- **Empty state**: the card keeps its exact height — rings, watermark and one
  seed at the centre — and adds `Your first finished block plants the first
  seed.` under the caption. `0 sessions · 0 min woven`, never "nothing yet"
  as a scold.
- **Still on purpose.** The canvas has no animation, no hover, no scroll
  parallax; it repaints only when the set of completed blocks changes. The disk
  above is the one moving thing in the app (§9).

### 4.9 Seven-day heatmap

- Column per day, 4 px gutters: minutes `footnote` `inkFaint` (blank when 0) → 4
  → bar → 8 → weekday `footnote` (`ink` 600 for today, `inkFaint` otherwise) → 4
  → 3 px `sage` dot (today only; other days reserve the space).
- Bar: width = column, height 6–76 px proportional to the week's best, radius
  **`min(AppRadius.control, height / 2)`** — the same squircle family as every
  control, so even the shortest stub reads as a rounded mark.
- Fill `sage` at `28 % + 72 % × ratio`; an empty day is a 6 px `sunken` bar, never
  a red or grey "miss". No gridlines, no axis, no legend.

### 4.10 List rows (Recent blocks)

- Row height 58, no card: rows sit on `canvas`, separated by 1 px `divider`
  inset 16 px from the left, never after the last row.
- Leading: a 6 px dot — `sage` for completed, `amber` for unfinished.
- Title `rowTitle` in `ink`; meta `meta` in `inkFaint`
  (`12/15 · 15:05 · +02:40 over`); trailing `footnote` in `inkFaint`
  (`25m plan`).
- The whole row is not tappable (nothing to open); no ripple, no chevron.

### 4.11 Inset group card (Settings)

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

### 4.12 Dialogs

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
  meta → 4 → presence 16 → 4 → hint → flexible → deck 52 → 16 + dock reserve 96.
  Flexible gaps absorb height, so 390 × 844 never scrolls and never overflows, and
  the deck is the only thing between the hint and the dock.
- **History rhythm**: header → 16 → bento row → 16 → generative canvas card →
  16 → `Last 7 days` + heatmap → 24 → `Recent blocks` + rows → 96 dock reserve.
  Numbers you can read, then numbers you can feel, then the log.
- **Widths**: content max 520 on tablets (single column), 640 for the two-column
  tablet timer (disk left 5 : controls right 4, 36 px gutter).

---

## 6. Depth & Elevation

| Level | Use | Light | Dark |
| --- | --- | --- | --- |
| 0 | Canvas | — | — |
| 1 | Card / inset group | 1 px `#E7E3DA`, shadow `rgba(28,28,30,.04) blur 10 y+2` | 1 px `#26282D`, no shadow |
| 2 | Active segment, deck sound capsule | `#FFFFFF` + `rgba(28,28,30,.06) blur 6 y+1` | `#141519` + 1 px `#26282D` |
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
- Do keep the deck's reset square in the row whenever a block is in flight, so
  the way out is never hidden.
- Do let the presence line stay quiet: one dot, one sentence, no tap target, no
  badge, no names.
- Do let the canvas only accumulate — every finished block adds a grain, and
  nothing is ever removed from the picture.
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
- Don't draw an empty day, a skipped block or a warning colour into the focus
  canvas; a missing block is simply not a grain.
- Don't turn the presence line into social UI — no avatar stack, no "3 friends
  focusing now", no notification when the number changes.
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
  `min(width − 44, 346, height − 378)` — 262 px at 360 × 640 — so the control
  deck never slides under the floating dock, and the column scrolls rather than
  compressing gaps below 8 px. The preset track scrolls horizontally inside its
  capsule.
- **Tablet (650–1099)**: timer becomes two columns — disk (5) left, header /
  presets / control deck / today card (4) right, 36 px gutter, page padding 32.
  The deck reads its own width: below 300 px (a 650 px tablet's right column) the
  sound capsule drops to an icon square (§4.5). History and Settings keep one
  column at max 520 px, centred.
- **Desktop (≥ 1100)**: same as tablet with a 640 px content cap; no separate
  layout is invented.
- **Dark mode**: driven by `ThemeMode.system|light|dark`; dark is a true-OLED
  `#0B0C0E` canvas, not a dimmed light theme. Hairlines carry the structure that
  shadows carry in light mode.
- **Text scaling**: layout tolerates `textScaler` up to 1.2; above that the
  screens scroll. No control is smaller than a 36 × 36 hit area, the control deck
  is 52 tall at every size (the standalone pill is 54), and the deck drops the
  sound word below 300 px of deck width instead of shrinking type.

---

## 9. Motion

- Durations: 120 ms (press), 180–220 ms (segment/dock/toggle; the deck's reset
  square settles into the row in 200 ms), 340 ms (disk tween), 3 s (snackbar).
- Curves: `easeOutCubic` for enters, `easeInOut` for state swaps, `linear` only
  for the disk's progress tween.
- Animate colour, opacity and scale. Never animate the height of a page block.
- The disk's 340 ms linear tween is the only motion that runs continuously; it
  exists so a 10 fps state update still reads as time moving.
- Nothing else moves on its own: the presence line appears once and then holds,
  and the focus canvas is a still picture that repaints only when a block is
  finished. No shimmer, no breathing glow, no confetti.

---

## 10. Implementation Map

| Token / component | Where |
| --- | --- |
| `AppSpace`, `AppRadius`, `AppStroke` | `lib/common/tokens.dart` |
| `AppPalette`, `AppText`, `SpiralColors`, `GardenColors` | `lib/common/tokens.dart` |
| `ThemeData` assembly (tokens only) | `lib/common/theme.dart` |
| Page header | `lib/widgets/app_page_header.dart` |
| Floating dock | `lib/widgets/floating_dock.dart` |
| Inset segmented capsule | `lib/widgets/inset_segmented.dart` |
| Quiet switch | `lib/widgets/quiet_switch.dart` |
| Primary pill | `lib/widgets/primary_pill.dart` |
| Control deck (sound · action · reset) | `lib/widgets/control_deck.dart` |
| Card, surface, divider, eyebrow | `lib/widgets/hairline_card.dart` |
| Dot, icon button, heatmap bar | `lib/widgets/atoms.dart` |
| Disk painting | `lib/widgets/visual_disk_painter.dart` |
| Presence line (body doubling) | `lib/widgets/presence_line.dart`, `lib/providers/presence_provider.dart` |
| Focus canvas painting | `lib/widgets/focus_garden_painter.dart`, `lib/providers/garden_provider.dart` |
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
   grep -rn "Color(0x\|BorderRadius.circular\|fontSize" lib/screens/   # → no output
   flutter test test/app_test.dart                            # → all pass
   ```
   `test/app_test.dart` contains a `design tokens` group that fails if any file
   under `lib/screens/` writes a raw colour, radius or type size, and a widget
   test that fails if Timer, History and Settings do not put their title on the
   same pixel.
4. **Changing the system** means changing `tokens.dart` and this document
   together — never a one-off number in a screen.
