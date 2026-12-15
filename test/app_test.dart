import 'dart:convert';
import 'dart:io';
import 'dart:math' as math;

import 'package:adhd_visual_timer/app.dart';
import 'package:adhd_visual_timer/common/tokens.dart';
import 'package:adhd_visual_timer/common/utils.dart';
import 'package:adhd_visual_timer/data/models/focus_session.dart';
import 'package:adhd_visual_timer/data/models/timer_status.dart';
import 'package:adhd_visual_timer/providers/garden_provider.dart';
import 'package:adhd_visual_timer/providers/presence_provider.dart';
import 'package:adhd_visual_timer/widgets/app_page_header.dart';
import 'package:adhd_visual_timer/widgets/focus_garden_painter.dart';
import 'package:adhd_visual_timer/widgets/primary_pill.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';

/// A running timer never settles: its 100 ms ticker keeps the disk moving, so
/// `pumpAndSettle` would run out of frames. A started block is advanced by hand
/// instead — one frame for the state change, 300 ms for the deck's 200 ms width
/// animation.
Future<void> pumpRunning(WidgetTester tester) async {
  await tester.pump();
  await tester.pump(const Duration(milliseconds: 300));
}

/// A stand-in room so the body-doubling line can be asserted exactly.
class _FakePresence implements PresenceRepository {
  const _FakePresence(this.count);

  final int count;

  @override
  Future<int> watchingNow(DateTime now) async => count;
}

/// A stored block, as the repository would have written it.
Map<String, dynamic> sessionJson({
  required String id,
  required DateTime endedAt,
  required int minutes,
  bool completed = true,
}) {
  return FocusSession(
    id: id,
    startedAt: endedAt.subtract(Duration(minutes: minutes)),
    endedAt: endedAt,
    focused: Duration(minutes: minutes),
    planned: Duration(minutes: minutes),
    completed: completed,
  ).toJson();
}

void main() {
  group('formatClock', () {
    test('pads minutes and seconds', () {
      expect(formatClock(Duration.zero), '00:00');
      expect(formatClock(const Duration(minutes: 10)), '10:00');
      expect(formatClock(const Duration(minutes: 9, seconds: 5)), '09:05');
    });

    test('switches to h:mm:ss past an hour', () {
      expect(
        formatClock(const Duration(hours: 1, minutes: 2, seconds: 3)),
        '1:02:03',
      );
    });

    test('never renders a negative clock', () {
      expect(formatClock(const Duration(seconds: -30)), '00:00');
    });
  });

  group('formatHourMinute', () {
    test('drops seconds and keeps 24 h padding', () {
      expect(formatHourMinute(DateTime(2026, 12, 15, 15, 5, 42)), '15:05');
      expect(formatHourMinute(DateTime(2026, 12, 15, 9, 0)), '09:00');
      expect(formatHourMinute(DateTime(2026, 12, 15, 0, 7)), '00:07');
    });
  });

  group('TimerState', () {
    test('starts idle with a full disk', () {
      final TimerState state = TimerState.initial(minutes: 25);
      expect(state.phase, TimerPhase.idle);
      expect(state.remaining, const Duration(minutes: 25));
      expect(state.progress, 1.0);
      expect(state.overrunTime, Duration.zero);
      expect(state.hasStarted, isFalse);
    });

    test('progress follows the remaining ratio', () {
      final TimerState state = TimerState.initial(minutes: 10).copyWith(
        phase: TimerPhase.running,
        remaining: const Duration(minutes: 5),
      );
      expect(state.progress, closeTo(0.5, 0.001));
    });

    test('progress never goes below zero', () {
      final TimerState state = TimerState.initial(minutes: 10)
          .copyWith(phase: TimerPhase.overrun, remaining: Duration.zero);
      expect(state.progress, 0.0);
    });

    test('overrun only counts time past the plan', () {
      final TimerState state = TimerState.initial(minutes: 10).copyWith(
        phase: TimerPhase.overrun,
        elapsed: const Duration(minutes: 12, seconds: 14),
        remaining: Duration.zero,
      );
      expect(state.overrunTime, const Duration(minutes: 2, seconds: 14));
      expect(state.isOverrun, isTrue);
    });

    test('copyWith keeps the current sound when not given one', () {
      final TimerState state = TimerState.initial(minutes: 10)
          .copyWith(phase: TimerPhase.running);
      expect(state.sound.label, 'Silence');
      expect(state.totalMinutes, 10);
    });
  });

  group('FocusSession', () {
    test('survives a JSON round trip', () {
      final FocusSession session = FocusSession(
        id: '1',
        startedAt: DateTime(2026, 12, 15, 14, 20),
        endedAt: DateTime(2026, 12, 15, 14, 30),
        focused: const Duration(minutes: 10),
        planned: const Duration(minutes: 10),
        completed: true,
      );
      final FocusSession restored = FocusSession.fromJson(session.toJson());
      expect(restored.id, '1');
      expect(restored.focused, const Duration(minutes: 10));
      expect(restored.planned, const Duration(minutes: 10));
      expect(restored.completed, isTrue);
      expect(restored.focusedMinutes, 10);
      expect(restored.endedAt, session.endedAt);
    });

    test('falls back to safe values on junk input', () {
      final FocusSession restored = FocusSession.fromJson(
        const <String, dynamic>{},
      );
      expect(restored.id, '');
      expect(restored.focused, Duration.zero);
      expect(restored.completed, isFalse);
    });
  });

  group('design tokens', () {
    test('spacing is the 4-point scale and nothing else', () {
      expect(
        <double>[
          AppSpace.xs,
          AppSpace.sm,
          AppSpace.md,
          AppSpace.lg,
          AppSpace.xl,
          AppSpace.xxl,
        ],
        <double>[4, 8, 12, 16, 24, 32],
      );
      expect(AppSpace.page, 22);
      expect(AppSpace.dockReserve, 96);
    });

    test('radii are one five-step family', () {
      expect(AppRadius.inner, 10);
      expect(AppRadius.control, 14);
      expect(AppRadius.card, 16);
      expect(AppRadius.dock, 20);
      expect(AppRadius.full, 999);
      // Every control shares the 14–16 squircle family; nothing is a 20+ pill
      // except the dock shell and the circles.
      expect(AppRadius.control, lessThanOrEqualTo(AppRadius.card));
      expect(AppRadius.card, lessThan(AppRadius.dock));
    });

    test('stroke is one hairline', () {
      expect(AppStroke.hairline, 1.0);
    });

    test('screens draw only through tokens', () {
      final Directory screens = Directory('lib/screens');
      expect(screens.existsSync(), isTrue);
      final List<File> files = screens
          .listSync(recursive: true)
          .whereType<File>()
          .where((File f) => f.path.endsWith('.dart'))
          .toList();
      expect(files, isNotEmpty);
      for (final File file in files) {
        final String source = file.readAsStringSync();
        expect(
          source.contains('Color(0x'),
          isFalse,
          reason: '${file.path} writes a raw colour; use AppPalette',
        );
        expect(
          source.contains('BorderRadius.circular'),
          isFalse,
          reason: '${file.path} writes its own radius; use a widget or AppRadius',
        );
        expect(
          source.contains('fontSize'),
          isFalse,
          reason: '${file.path} writes its own type size; use AppText',
        );
      }
    });
  });

  testWidgets('opens straight on the timer screen', (
    WidgetTester tester,
  ) async {
    SharedPreferences.setMockInitialValues(const <String, Object>{});
    await tester.pumpWidget(const ProviderScope(child: AdhdTimerApp()));
    await tester.pump();

    expect(find.text('Start focus'), findsOneWidget);
    expect(find.byKey(const ValueKey<String>('deck-sound')), findsOneWidget);
    expect(find.byKey(const ValueKey<String>('deck-action')), findsOneWidget);
    // Idle has nothing to reset: the deck is two pieces, not three.
    expect(find.byKey(const ValueKey<String>('deck-reset')), findsNothing);
    expect(find.byKey(const ValueKey<String>('preset-10')), findsOneWidget);
    expect(find.byKey(const ValueKey<String>('preset-add')), findsOneWidget);
    // Idle clock for the default ten-minute block.
    expect(find.text('10:00'), findsOneWidget);
  });

  testWidgets('presets share one row at 390 px', (WidgetTester tester) async {
    SharedPreferences.setMockInitialValues(const <String, Object>{});
    tester.view.physicalSize = const Size(780, 1688);
    tester.view.devicePixelRatio = 2.0;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);

    await tester.pumpWidget(const ProviderScope(child: AdhdTimerApp()));
    await tester.pump();

    final Set<double> tops = <String>['10', '15', '25', '45'].map((
      String value,
    ) {
      final RenderBox box = tester.renderObject<RenderBox>(
        find.byKey(ValueKey<String>('preset-$value')),
      );
      return box.localToGlobal(Offset.zero).dy.roundToDouble();
    }).toSet();
    expect(tops.length, 1, reason: 'all four presets share one row');
  });

  testWidgets('picking a preset updates the clock', (
    WidgetTester tester,
  ) async {
    SharedPreferences.setMockInitialValues(const <String, Object>{});
    await tester.pumpWidget(const ProviderScope(child: AdhdTimerApp()));
    await tester.pump();

    await tester.tap(find.byKey(const ValueKey<String>('preset-45')));
    await tester.pumpAndSettle();

    expect(find.text('45:00'), findsOneWidget);
  });

  testWidgets('the sound end of the deck cycles one word at a time', (
    WidgetTester tester,
  ) async {
    SharedPreferences.setMockInitialValues(const <String, Object>{});
    await tester.pumpWidget(const ProviderScope(child: AdhdTimerApp()));
    await tester.pump();

    expect(find.text('Silence'), findsOneWidget);
    await tester.tap(find.byKey(const ValueKey<String>('deck-sound')));
    await tester.pumpAndSettle();
    expect(find.text('Brown'), findsOneWidget);

    await tester.tap(find.byKey(const ValueKey<String>('deck-sound')));
    await tester.pumpAndSettle();
    expect(find.text('Rain'), findsOneWidget);

    await tester.tap(find.byKey(const ValueKey<String>('deck-sound')));
    await tester.pumpAndSettle();
    expect(find.text('Fire'), findsOneWidget);

    await tester.tap(find.byKey(const ValueKey<String>('deck-sound')));
    await tester.pumpAndSettle();
    expect(find.text('Silence'), findsOneWidget);
  });

  testWidgets('the deck is one 52 px row at 390 px', (
    WidgetTester tester,
  ) async {
    SharedPreferences.setMockInitialValues(const <String, Object>{});
    tester.view.physicalSize = const Size(780, 1688);
    tester.view.devicePixelRatio = 2.0;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);

    await tester.pumpWidget(const ProviderScope(child: AdhdTimerApp()));
    await tester.pump();

    final Rect sound = tester.getRect(
      find.byKey(const ValueKey<String>('deck-sound')),
    );
    final Rect action = tester.getRect(
      find.byKey(const ValueKey<String>('deck-action')),
    );
    expect(sound.height, 52, reason: 'sound capsule is deck height');
    expect(action.height, 52, reason: 'action pill is deck height');
    expect(sound.top, action.top, reason: 'both pieces sit on one row');
    expect(
      action.left,
      greaterThanOrEqualTo(sound.right),
      reason: 'sound and action never overlap',
    );

    await tester.tap(find.text('Start focus'));
    await pumpRunning(tester);

    final Rect runningAction = tester.getRect(
      find.byKey(const ValueKey<String>('deck-action')),
    );
    final Rect reset = tester.getRect(
      find.byKey(const ValueKey<String>('deck-reset')),
    );
    expect(reset.width, 52);
    expect(reset.height, 52);
    expect(reset.top, runningAction.top, reason: 'reset joins the same row');
    expect(runningAction.right, lessThanOrEqualTo(reset.left));
    expect(tester.takeException(), isNull);
  });

  testWidgets('the deck never overflows at 360 px, in any sound state', (
    WidgetTester tester,
  ) async {
    SharedPreferences.setMockInitialValues(const <String, Object>{});
    tester.view.physicalSize = const Size(720, 1280);
    tester.view.devicePixelRatio = 2.0;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);

    await tester.pumpWidget(const ProviderScope(child: AdhdTimerApp()));
    await tester.pump();

    for (int i = 0; i < 4; i++) {
      final Rect sound = tester.getRect(
        find.byKey(const ValueKey<String>('deck-sound')),
      );
      final Rect action = tester.getRect(
        find.byKey(const ValueKey<String>('deck-action')),
      );
      expect(sound.left, closeTo(22, 0.01), reason: 'deck starts on the page gutter');
      expect(
        action.right,
        closeTo(360 - 22, 0.01),
        reason: 'idle deck ends on the gutter',
      );
      expect(tester.takeException(), isNull);
      await tester.tap(find.byKey(const ValueKey<String>('deck-sound')));
      await tester.pumpAndSettle();
    }

    await tester.tap(find.text('Start focus'));
    await pumpRunning(tester);
    final Rect reset = tester.getRect(
      find.byKey(const ValueKey<String>('deck-reset')),
    );
    expect(
      reset.right,
      closeTo(360 - 22, 0.01),
      reason: 'reset closes the deck on the gutter',
    );
    expect(tester.takeException(), isNull);
  });

  testWidgets('reset appears only while a block is in flight', (
    WidgetTester tester,
  ) async {
    SharedPreferences.setMockInitialValues(const <String, Object>{});
    await tester.pumpWidget(const ProviderScope(child: AdhdTimerApp()));
    await tester.pump();

    expect(find.byKey(const ValueKey<String>('deck-reset')), findsNothing);

    await tester.tap(find.text('Start focus'));
    await pumpRunning(tester);
    expect(find.byKey(const ValueKey<String>('deck-reset')), findsOneWidget);

    await tester.tap(find.byKey(const ValueKey<String>('deck-reset')));
    await tester.pumpAndSettle();
    expect(find.byKey(const ValueKey<String>('deck-reset')), findsNothing);
    expect(find.text('Start focus'), findsOneWidget);
  });

  testWidgets('pausing swaps the action to Resume in the same row', (
    WidgetTester tester,
  ) async {
    SharedPreferences.setMockInitialValues(const <String, Object>{});
    await tester.pumpWidget(const ProviderScope(child: AdhdTimerApp()));
    await tester.pump();

    await tester.tap(find.text('Start focus'));
    await tester.pump();
    await tester.tap(find.text('Pause'));
    await tester.pumpAndSettle();

    expect(find.text('Resume'), findsOneWidget);
    expect(find.byKey(const ValueKey<String>('deck-reset')), findsOneWidget);
  });

  testWidgets('the running state is ink outlined, not a different colour', (
    WidgetTester tester,
  ) async {
    SharedPreferences.setMockInitialValues(const <String, Object>{});
    await tester.pumpWidget(const ProviderScope(child: AdhdTimerApp()));
    await tester.pump();

    expect(
      tester.widget<PrimaryPill>(find.byType(PrimaryPill)).style,
      PrimaryPillStyle.solid,
    );

    await tester.tap(find.text('Start focus'));
    await tester.pump();

    expect(find.text('Pause'), findsOneWidget);
    expect(
      tester.widget<PrimaryPill>(find.byType(PrimaryPill)).style,
      PrimaryPillStyle.outlined,
    );
  });

  testWidgets('dock switches to history and settings', (
    WidgetTester tester,
  ) async {
    SharedPreferences.setMockInitialValues(const <String, Object>{});
    await tester.pumpWidget(const ProviderScope(child: AdhdTimerApp()));
    await tester.pump();

    await tester.tap(find.byKey(const ValueKey<String>('dock-history')));
    await tester.pumpAndSettle();
    expect(find.text('Your focus'), findsOneWidget);

    await tester.tap(find.byKey(const ValueKey<String>('dock-settings')));
    await tester.pumpAndSettle();
    expect(find.text('Gentle haptics'), findsOneWidget);
  });

  testWidgets('all three screens put their header on the same pixel', (
    WidgetTester tester,
  ) async {
    SharedPreferences.setMockInitialValues(const <String, Object>{});
    tester.view.physicalSize = const Size(780, 1688);
    tester.view.devicePixelRatio = 2.0;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);

    await tester.pumpWidget(const ProviderScope(child: AdhdTimerApp()));
    await tester.pumpAndSettle();

    final Finder timerTitle = find.descendant(
      of: find.byType(AppPageHeader),
      matching: find.text('Right now'),
    );
    final Offset timerTopLeft = tester.getTopLeft(timerTitle);

    await tester.tap(find.byKey(const ValueKey<String>('dock-history')));
    await tester.pumpAndSettle();
    final Offset historyTopLeft = tester.getTopLeft(
      find.descendant(
        of: find.byType(AppPageHeader),
        matching: find.text('Your focus'),
      ),
    );

    await tester.tap(find.byKey(const ValueKey<String>('dock-settings')));
    await tester.pumpAndSettle();
    final Offset settingsTopLeft = tester.getTopLeft(
      find.descendant(
        of: find.byType(AppPageHeader),
        matching: find.text('Settings'),
      ),
    );

    expect(historyTopLeft.dx, timerTopLeft.dx);
    expect(historyTopLeft.dy, timerTopLeft.dy);
    expect(settingsTopLeft.dx, timerTopLeft.dx);
    expect(settingsTopLeft.dy, timerTopLeft.dy);
  });

  group('silent body doubling', () {
    test('the local room stays between 140 and 240 all day', () {
      for (int hour = 0; hour < 24; hour++) {
        for (final int minute in <int>[0, 17, 40, 59]) {
          final int count = localWatchingCount(
            DateTime(2026, 12, 15, hour, minute),
          );
          expect(count, inInclusiveRange(140, 240));
        }
      }
    });

    test('the room is busier after dinner than at four in the morning', () {
      expect(
        localWatchingCount(DateTime(2026, 12, 15, 21, 10)),
        greaterThan(localWatchingCount(DateTime(2026, 12, 15, 4, 0))),
      );
    });

    test('the sentence counts this phone only while a block runs', () {
      const Presence alone = Presence(others: 184);
      expect(alone.sentence, '184 watching dots with you');
      expect(alone.total, 184);
      expect(
        const Presence(others: 184, you: 1).sentence,
        '185 watching dots with you',
      );
      expect(const Presence(others: 0, you: 1).sentence,
          '1 watching dot with you');
    });

    testWidgets('the line sits under the disk and adds one when focus starts', (
      WidgetTester tester,
    ) async {
      SharedPreferences.setMockInitialValues(const <String, Object>{});
      await tester.pumpWidget(
        ProviderScope(
          overrides: <Override>[
            presenceRepositoryProvider.overrideWithValue(
              const _FakePresence(200),
            ),
          ],
          child: const AdhdTimerApp(),
        ),
      );
      await tester.pumpAndSettle();

      expect(find.text('200 watching dots with you'), findsOneWidget);

      await tester.tap(find.text('Start focus'));
      await pumpRunning(tester);

      expect(find.text('201 watching dots with you'), findsOneWidget);
      expect(find.text('200 watching dots with you'), findsNothing);
    });
  });

  group('generative focus canvas', () {
    test('only completed blocks become grains, oldest first', () {
      final GardenPiece piece = GardenPiece.from(<FocusSession>[
        FocusSession(
          id: 'b',
          startedAt: DateTime(2026, 12, 14, 10),
          endedAt: DateTime(2026, 12, 14, 10, 25),
          focused: const Duration(minutes: 25),
          planned: const Duration(minutes: 25),
          completed: true,
        ),
        FocusSession(
          id: 'thrown-away',
          startedAt: DateTime(2026, 12, 15, 9),
          endedAt: DateTime(2026, 12, 15, 9, 4),
          focused: const Duration(minutes: 4),
          planned: const Duration(minutes: 25),
        ),
        FocusSession(
          id: 'a',
          startedAt: DateTime(2026, 12, 13, 21),
          endedAt: DateTime(2026, 12, 13, 21, 10),
          focused: const Duration(minutes: 10),
          planned: const Duration(minutes: 10),
          completed: true,
        ),
      ]);

      expect(piece.count, 2);
      expect(piece.minutes, 35);
      expect(piece.grains.first.id, 'a');
      expect(piece.grains.last.id, 'b');
      expect(GardenPiece.from(const <FocusSession>[]).isEmpty, isTrue);
    });

    test('each grain turns by the golden angle and moves outward', () {
      const int count = 12;
      for (int i = 1; i < count; i++) {
        final Offset previous = FocusGardenPainter.unitOffset(i - 1, count);
        final Offset current = FocusGardenPainter.unitOffset(i, count);
        final double before = math.atan2(previous.dy, previous.dx);
        double step = math.atan2(current.dy, current.dx) - before;
        step %= 2 * math.pi;
        if (step < 0) step += 2 * math.pi;
        expect(step, closeTo(FocusGardenPainter.goldenAngle, 1e-9));
        expect(
          current.distance,
          greaterThan(previous.distance),
          reason: 'the piece only ever grows outward',
        );
      }
    });

    testWidgets('history weaves the piece and captions it', (
      WidgetTester tester,
    ) async {
      final List<int> minutes = <int>[10, 15, 25, 25, 45, 10, 15, 25, 45, 25, 15, 10];
      final List<Map<String, dynamic>> rows = <Map<String, dynamic>>[
        for (int i = 0; i < minutes.length; i++)
          sessionJson(
            id: 'session-$i',
            endedAt: DateTime(2026, 12, 15 - (i ~/ 2), 12 + i % 2, 5),
            minutes: minutes[i],
          ),
        // A block that was thrown away is not a grain.
        sessionJson(
          id: 'thrown-away',
          endedAt: DateTime(2026, 12, 15, 8),
          minutes: 5,
          completed: false,
        ),
      ];
      SharedPreferences.setMockInitialValues(<String, Object>{
        'focus_sessions_v1': jsonEncode(rows),
      });

      await tester.pumpWidget(const ProviderScope(child: AdhdTimerApp()));
      await tester.pumpAndSettle();
      await tester.tap(find.byKey(const ValueKey<String>('dock-history')));
      await tester.pumpAndSettle();

      expect(find.text("THIS MONTH'S PIECE"), findsOneWidget);
      expect(find.text('12 sessions · 265 min woven'), findsOneWidget);
      expect(find.text('since Dec'), findsOneWidget);

      final FocusGardenPainter painter = tester
          .widget<CustomPaint>(
            find
                .descendant(
                  of: find.byType(FocusGardenCanvas),
                  matching: find.byType(CustomPaint),
                )
                .first,
          )
          .painter! as FocusGardenPainter;
      expect(painter.grains.length, 12);
    });

    testWidgets('an empty piece still renders its first seed', (
      WidgetTester tester,
    ) async {
      SharedPreferences.setMockInitialValues(const <String, Object>{});

      await tester.pumpWidget(const ProviderScope(child: AdhdTimerApp()));
      await tester.pumpAndSettle();
      await tester.tap(find.byKey(const ValueKey<String>('dock-history')));
      await tester.pumpAndSettle();

      expect(find.text('0 sessions · 0 min woven'), findsOneWidget);
      expect(
        find.text('Your first finished block plants the first seed.'),
        findsOneWidget,
      );
      final FocusGardenPainter painter = tester
          .widget<CustomPaint>(
            find
                .descendant(
                  of: find.byType(FocusGardenCanvas),
                  matching: find.byType(CustomPaint),
                )
                .first,
          )
          .painter! as FocusGardenPainter;
      expect(painter.grains, isEmpty);
      expect(tester.takeException(), isNull);
    });
  });
}
