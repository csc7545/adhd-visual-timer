import 'dart:io';

import 'package:adhd_visual_timer/app.dart';
import 'package:adhd_visual_timer/common/tokens.dart';
import 'package:adhd_visual_timer/common/utils.dart';
import 'package:adhd_visual_timer/data/models/focus_session.dart';
import 'package:adhd_visual_timer/data/models/timer_status.dart';
import 'package:adhd_visual_timer/widgets/app_page_header.dart';
import 'package:adhd_visual_timer/widgets/primary_pill.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';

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
    expect(find.text('Take a breath'), findsOneWidget);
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

  testWidgets('sound pill cycles through the soundscapes', (
    WidgetTester tester,
  ) async {
    SharedPreferences.setMockInitialValues(const <String, Object>{});
    await tester.pumpWidget(const ProviderScope(child: AdhdTimerApp()));
    await tester.pump();

    await tester.tap(find.byKey(const ValueKey<String>('sound-pill')));
    await tester.pumpAndSettle();
    expect(find.text('Brown noise'), findsOneWidget);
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
}
