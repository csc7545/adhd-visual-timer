import 'package:adhd_visual_timer/app.dart';
import 'package:adhd_visual_timer/common/utils.dart';
import 'package:adhd_visual_timer/data/models/focus_session.dart';
import 'package:adhd_visual_timer/data/models/timer_status.dart';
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
      final TimerState state = TimerState.initial(minutes: 10).copyWith(
        phase: TimerPhase.overrun,
        remaining: Duration.zero,
      );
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
      final TimerState state = TimerState.initial(minutes: 10).copyWith(
        phase: TimerPhase.running,
      );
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
      final FocusSession restored = FocusSession.fromJson(const <String, dynamic>{});
      expect(restored.id, '');
      expect(restored.focused, Duration.zero);
      expect(restored.completed, isFalse);
    });
  });

  testWidgets('opens straight on the timer screen', (WidgetTester tester) async {
    SharedPreferences.setMockInitialValues(const <String, Object>{});
    await tester.pumpWidget(const ProviderScope(child: AdhdTimerApp()));
    await tester.pump();

    expect(find.text('Start focus'), findsOneWidget);
    expect(find.text('Take a breath (reset)'), findsOneWidget);
    expect(find.text('+ Custom'), findsOneWidget);
    // Short labels keep the presets on one line at 390 px.
    expect(find.text('10m'), findsOneWidget);
    expect(find.text('45m'), findsOneWidget);
  });

  testWidgets('preset chips stay on a single line at 390 px', (
    WidgetTester tester,
  ) async {
    SharedPreferences.setMockInitialValues(const <String, Object>{});
    tester.view.physicalSize = const Size(780, 1688);
    tester.view.devicePixelRatio = 2.0;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);

    await tester.pumpWidget(const ProviderScope(child: AdhdTimerApp()));
    await tester.pump();

    final Iterable<Element> labels = <String>['10m', '15m', '25m', '45m', '+ Custom']
        .map((String label) => tester.element(find.text(label)));
    final Set<double> tops = labels
        .map((Element element) {
          final RenderBox box = element.renderObject! as RenderBox;
          return box.localToGlobal(Offset.zero).dy.roundToDouble();
        })
        .toSet();
    expect(tops.length, 1, reason: 'all five chips share one row');
  });
}
