<div align="center">

# ⏱️ ADHD Timer: Visual Focus

**A no-shame focus timer for brains that don't feel time.**

Time as something you *see*, not something you calculate.

`Flutter` · `Riverpod` · `CustomPainter` · `Free core`

</div>

---

## What this is

Most ADHD timer apps fail at four things, and their 1-star reviews say so:

| What breaks | What this app does instead |
| --- | --- |
| The timer dies when the phone is locked | Runs outside the app: Live Activity / foreground notification (week 2) |
| Shame mechanics — dead trees, broken streaks, red zeros | Nothing counts as a failure. No streak exists to break |
| Basics locked behind a subscription | Core timer is free, with no account and no server |
| You must enter a task before starting | Open app → tap once → it's running |

Instead of digits counting down, a **disk physically shrinks** — the remaining time is an area you can read at a glance, which is exactly what time blindness needs.

📄 Full product spec, market data, screen specs, No-Shame rules and the 2-week launch plan: [`docs/PRD.md`](docs/PRD.md)

> **Status: skeleton (v0.1.0).** The three screens, the drift-free timer state machine, the visual disk and local session storage are implemented. Lock-screen surfaces, in-app review, persisted settings and sound assets are scheduled for week 2 — see the roadmap in the PRD (F-11 … F-16).

---

## No-Shame UX principles

1. **Nothing is a failure.** There is no streak, no penalty, no "you missed a day".
2. **Time is shown as area**, not as a number you have to interpret.
3. **One tap to start.** No onboarding, no login, no task list.
4. **Reset is free.** Stopping leaves no trace and asks no questions.
5. **Stay or stop, both fine.** Overtime counts up quietly, with a soft haptic instead of an alarm.
6. **The core is free forever.** Paid extras, if they ever exist, are themes and sound packs — never the timer.

---

## Screens

| | Screen | What it does |
| --- | --- | --- |
| ① | **Timer** | Presets (10 / 15 / 25 / 45 min + custom), the shrinking disk, one quiet body-doubling line (`185 watching dots with you`), one 52 px control deck (soundscape · start/pause/resume · reset). Two columns from 650 px. |
| ② | **History** | Today and week totals, the generative focus canvas, a 7-day heatmap, the last five blocks. Empty cells are grey, never red; a skipped day leaves no mark on the canvas. |
| ③ | **Settings** | Haptics, keep-screen-on, theme (system / light / OLED dark), clear local history. |

### Silent body doubling

Starting is the hard part, so the timer never says you are alone: under the disk
sits one line — a 6 px sage dot and `184 watching dots with you` — with no
names, no avatars, no chat and no notifications. The count comes from
`PresenceRepository` (140–240 people, shaped by the hour, this phone added while
a block runs) and it is a one-line swap to a Cloudflare Worker or Supabase
endpoint. A missing number is never an error; the line simply holds its space.

### Generative focus canvas

Every finished block becomes a grain on the History screen: placed on the golden
angle (137.508°), sized and lit by how long it lasted — pale sage seeds for five
minutes, warm gold blooms with a soft halo for twenty-five and up — so the piece
only ever grows. Nothing is drawn for a reset block or a day off, and there is no
red anywhere in the palette it uses. `FocusGardenPainter` + `AppText` caption:
`12 sessions · 267 min woven`.

---

## Design

The whole UI follows one written design system: **[`DESIGN.md`](DESIGN.md)** — warm-paper
canvas, hairline-bordered cards, a floating pill dock, inset segmented capsules, a quiet
hairline switch and a bento summary row. Chrome stays colourless on purpose so the Fibonacci
disk is the only saturated thing on screen; the History canvas borrows the same sage-to-gold
ramp (`GardenColors`) to show finished blocks. Every number lives in one token layer,
`lib/common/tokens.dart` (`AppSpace`, `AppRadius`, `AppStroke`, `AppPalette`, `AppText`),
and matches the document one-to-one — screen code contains no raw colour, radius or type size.

---

## Tech stack

| Layer | Choice | Notes |
| --- | --- | --- |
| UI | Flutter + `material_ui` (Material 3) | Material moved out of the SDK into the `material_ui` package in Flutter 3.47; `package:flutter/material.dart` is deprecated, so this repo imports `package:material_ui/material_ui.dart`. Pastel light theme + true-black OLED dark theme. |
| State | `flutter_riverpod` 2.x | `NotifierProvider` for the timer, `AsyncNotifier` for sessions |
| Models | Hand-written immutable classes | `freezed_annotation` / `json_annotation` are declared and ready, but **no code generation is needed to run** |
| Layout | `ResponsiveLayout` | `isMobile` < 650 ≤ `isTablet` < 1100 ≤ `isDesktop` |
| Graphics | `CustomPainter` | Disk ring + area shrink (`√progress`) + 60 minute ticks |
| Audio | `just_audio` | Looping soundscapes; missing assets fail silently |
| Platform | `flutter_local_notifications`, `wakelock_plus`, `in_app_review` | Declared now, wired in week 2 |
| Storage | `shared_preferences` | One JSON string, 1,000 sessions max, device only |

**Why the timer does not drift:** remaining time is always recomputed as
`total - (accumulated + now - segmentStartedAt)`. The 100 ms ticker only decides how often the
UI is notified, so slow frames, a locked screen or a backgrounded app cannot make it lose time.

---

## Project layout

```
lib/
├── main.dart                       # ProviderScope
├── app.dart                        # MaterialApp + 3-tab shell (IndexedStack)
├── common/
│   ├── constants.dart              # presets, storage keys, sound assets, SoundOption
│   ├── tokens.dart                 # AppSpace, AppRadius, AppStroke, AppPalette, AppText, SpiralColors, GardenColors
│   ├── theme.dart                  # ThemeData assembled from the tokens (light + OLED)
│   ├── utils.dart                  # formatClock, isSameDay, weekdayLabel, monthLabel
│   └── sound_player.dart           # just_audio wrapper that never throws
├── data/
│   ├── models/
│   │   ├── timer_status.dart       # TimerPhase + TimerState (+ copyWith)
│   │   └── focus_session.dart      # stored block, toJson/fromJson
│   └── repositories/
│       └── session_repository.dart # shared_preferences persistence
├── providers/
│   ├── timer_provider.dart         # TimerNotifier: state machine, sound, wakelock
│   ├── session_provider.dart       # sessions + today/week/recent selectors
│   ├── presence_provider.dart      # silent body doubling: Presence + local/remote repository
│   ├── garden_provider.dart        # GardenPiece: completed blocks, oldest first
│   └── settings_provider.dart      # theme / haptics / keep-screen-on
├── screens/
│   ├── timer/timer_screen.dart     # ① presets, disk, controls, sound
│   ├── history/history_screen.dart # ② totals, heatmap, recent blocks
│   └── settings/settings_screen.dart # ③ settings
└── widgets/
    ├── responsive_layout.dart      # mobile / tablet / desktop breakpoints
    ├── floating_dock.dart          # blurred floating pill navigation
    ├── inset_segmented.dart        # preset + theme segmented capsules
    ├── hairline_card.dart          # card, divider, eyebrow
    ├── quiet_switch.dart           # 46 × 28 sage toggle
    ├── primary_pill.dart           # ink CTA pill (54 standalone / 52 in the deck)
    ├── control_deck.dart           # one 52 px row: sound · action · reset
    ├── presence_line.dart          # 6 px dot + `184 watching dots with you`
    ├── focus_garden_painter.dart   # golden-angle focus canvas + its grain geometry
    └── visual_disk_painter.dart    # Fibonacci phyllotaxis disk + VisualDisk

test/
└── app_test.dart                   # formatClock / TimerState / FocusSession + UI smoke tests

DESIGN.md                             # the design system this UI implements
```

---

## Getting started

```bash
flutter pub get
flutter run
```

Requirements: **Flutter 3.47+ / Dart 3.13+** on the stable channel (the floor comes from the
`material_ui` split). Last verified on **Flutter 3.50.3 / Dart 3.14.3**, Android + iOS platform
folders included.

Useful commands:

```bash
flutter analyze    # → No issues found!
flutter test       # → 34 tests, all passing
```

> **Before store submission:** the Android `applicationId` / iOS bundle id are still the
> generated `com.example.adhd_visual_timer`. Set your own identifier (and app icon) before the
> first release — it is painful to change once the app is live.

### Sound assets (optional today)

The sound toggle is wired, but the audio files are not in the repository. To enable real audio,
drop files into `assets/audio/` and uncomment the `assets:` block in `pubspec.yaml`:

```
assets/audio/brown_noise.mp3
assets/audio/rain.mp3
assets/audio/campfire.mp3
```

Until then, playback fails quietly and the timer keeps running (see `lib/common/sound_player.dart`).

---

## Roadmap

| Week | Scope |
| --- | --- |
| **1 (now)** | Core timer, visual disk, local history, themes, tablet layout |
| **2** | Lock screen / foreground notification, first-completion review prompt, persisted settings, sound assets, store listing |
| Later | Custom presets, ARB localisation (EN/KO/JA), JSON export/import |

---

## Privacy

No account, no server, no analytics SDK. Focus sessions live in
`shared_preferences` on the device and disappear when the app is deleted.
The review prompt (week 2) is the native platform sheet, not a network call.

---

## License

Private project, not yet licensed for reuse. © 2026 Choi Seongchan.

---

<details>
<summary>🇰🇷 한국어 요약</summary>

**ADHD Timer: Visual Focus** — 시간 감각이 둔한 사람을 위한, 죄책감 없는 비주얼 타이머.

- 숫자 대신 **원형 디스크가 물리적으로 줄어들어** 남은 시간이 한눈에 보입니다(`CustomPainter`).
- **No-Shame**: 스트릭·벌점·경고 팝업이 아예 없습니다. 중간에 멈추면 아무 일도 일어나지 않습니다.
- **원탭 시작**: 온보딩·로그인·할 일 입력 없이 앱을 켜면 바로 `Start`.
- **무료 코어**: 기본 타이머에 페이월을 두지 않는 전략입니다(수익화는 2차에서 테마·사운드팩만).
- 화면은 3개 — ① 타이머 ② 기록(제너러티브 캔버스 + 주간 히트맵) ③ 설정. 태블릿(650px 이상)은 2단 레이아웃.
- **무언의 바디 더블링**: 디스크 아래 한 줄, `184 watching dots with you` — 이름·아바타·채팅 없이 "같이 집중하는 사람이 있다"만 전합니다. 타이머가 돌면 내 자리 +1.
- **제너러티브 아트**: 완료한 블록마다 황금각(137.508°)으로 꽃 한 송이가 쌓여 기록 화면의 작품이 됩니다. 실패·빈 날·빨간색은 없고 오직 쌓이기만 합니다.
- 스택: Flutter · Riverpod · `ResponsiveLayout` · `shared_preferences` · `just_audio`.

**실행**

```bash
flutter pub get
flutter run      # Flutter 3.47+ / Dart 3.13+
```

기획 전문(시장 데이터·화면 명세·2주 로드맵)은 [`docs/PRD.md`](docs/PRD.md)에 있습니다.
현재 상태는 **뼈대(v0.1.0)**이고, 잠금화면 상시 노출·리뷰 요청·설정 영구 저장·사운드 에셋은 2주차 작업입니다.

</details>
