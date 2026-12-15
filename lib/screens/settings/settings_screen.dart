import 'package:material_ui/material_ui.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../common/constants.dart';
import '../../common/theme.dart';
import '../../providers/session_provider.dart';
import '../../providers/settings_provider.dart';
import '../../widgets/hairline_card.dart';
import '../../widgets/inset_segmented.dart';
import '../../widgets/quiet_switch.dart';

/// Screen 3. Deliberately small: sound, haptics, screen, theme, local data.
class SettingsScreen extends ConsumerWidget {
  const SettingsScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final AppSettings settings = ref.watch(settingsProvider);
    final SettingsNotifier notifier = ref.read(settingsProvider.notifier);
    final AppPalette p = AppPalette.of(context);

    return SafeArea(
      bottom: false,
      child: ListView(
        padding: const EdgeInsets.fromLTRB(22, 14, 22, 110),
        children: <Widget>[
          Eyebrow('Preferences', color: p.inkMuted),
          const SizedBox(height: 6),
          Text('Settings', style: AppText.screenTitle.copyWith(color: p.ink)),
          const SizedBox(height: 6),
          Text(
            'Small, private, local.',
            style: AppText.body.copyWith(color: p.inkMuted),
          ),
          const SizedBox(height: 26),
          const Eyebrow('Focus'),
          const SizedBox(height: 10),
          HairlineCard(
            radius: 18,
            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 2),
            child: Column(
              children: <Widget>[
                _SettingRow(
                  title: 'Gentle haptics',
                  subtitle: 'A soft tap when a block is done.',
                  control: QuietSwitch(
                    value: settings.haptics,
                    semanticsLabel: 'Gentle haptics',
                    onChanged: notifier.setHaptics,
                  ),
                ),
                const HairlineDivider(),
                _SettingRow(
                  title: 'Keep screen on',
                  subtitle: 'While a block is running. Saves battery when off.',
                  control: QuietSwitch(
                    value: settings.keepScreenOn,
                    semanticsLabel: 'Keep screen on while focusing',
                    onChanged: notifier.setKeepScreenOn,
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: 26),
          const Eyebrow('Appearance'),
          const SizedBox(height: 10),
          HairlineCard(
            radius: 18,
            padding: const EdgeInsets.fromLTRB(16, 16, 16, 16),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: <Widget>[
                Text('Theme', style: AppText.rowTitle.copyWith(color: p.ink)),
                const SizedBox(height: 2),
                Text(
                  'System follows your phone.',
                  style: AppText.meta.copyWith(color: p.inkFaint),
                ),
                const SizedBox(height: 12),
                InsetSegmented<ThemeMode>(
                  height: 38,
                  radius: 12,
                  cellRadius: 9,
                  minCellWidth: 60,
                  keyPrefix: 'theme',
                  options: <SegmentOption<ThemeMode>>[
                    for (final ThemeMode mode in ThemeMode.values)
                      SegmentOption<ThemeMode>(
                        value: mode,
                        label: _themeLabel(mode),
                        keyName: mode.name,
                        semanticsLabel: '${_themeLabel(mode)} theme',
                      ),
                  ],
                  selected: settings.themeMode,
                  onSelected: notifier.setThemeMode,
                ),
              ],
            ),
          ),
          const SizedBox(height: 26),
          const Eyebrow('Data'),
          const SizedBox(height: 10),
          HairlineCard(
            radius: 18,
            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 2),
            child: GestureDetector(
              behavior: HitTestBehavior.opaque,
              onTap: () => _confirmClear(context, ref),
              child: _SettingRow(
                title: 'Clear focus history',
                subtitle: 'Stored only on this device.',
                control: Icon(
                  Icons.delete_outline_rounded,
                  size: 16,
                  color: p.inkFaint,
                ),
              ),
            ),
          ),
          const SizedBox(height: 26),
          const Eyebrow('About'),
          const SizedBox(height: 10),
          HairlineCard(
            radius: 18,
            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 2),
            child: _SettingRow(
              title: 'Version',
              subtitle: null,
              control: Text(
                AppConstants.appVersion,
                style: AppText.meta.copyWith(color: p.inkFaint),
              ),
            ),
          ),
          const SizedBox(height: 20),
          Padding(
            padding: const EdgeInsets.only(right: 12),
            child: Text(
              'This app does not count failures. No streaks, no red marks, '
              'no "you missed a day".',
              style: AppText.meta.copyWith(color: p.inkFaint, height: 1.6),
            ),
          ),
          const SizedBox(height: 34),
          Center(
            child: Eyebrow(
              '${AppConstants.appName} — ${AppConstants.appTagline}',
              color: p.inkFaint.withAlpha(150),
            ),
          ),
        ],
      ),
    );
  }

  static String _themeLabel(ThemeMode mode) {
    switch (mode) {
      case ThemeMode.system:
        return 'System';
      case ThemeMode.light:
        return 'Light';
      case ThemeMode.dark:
        return 'OLED';
    }
  }

  Future<void> _confirmClear(BuildContext context, WidgetRef ref) async {
    final AppPalette p = AppPalette.of(context);
    final bool? confirmed = await showDialog<bool>(
      context: context,
      builder: (BuildContext dialogContext) => AlertDialog(
        title: const Text('Clear history?'),
        content: const Text(
          'Every saved block on this device will be removed. '
          'This cannot be undone.',
        ),
        actions: <Widget>[
          TextButton(
            onPressed: () => Navigator.of(dialogContext).pop(false),
            child: Text(
              'Cancel',
              style: AppText.body.copyWith(
                fontSize: 13,
                fontWeight: FontWeight.w600,
                color: p.inkFaint,
              ),
            ),
          ),
          TextButton(
            onPressed: () => Navigator.of(dialogContext).pop(true),
            child: Text(
              'Clear',
              style: AppText.body.copyWith(
                fontSize: 13,
                fontWeight: FontWeight.w600,
                color: p.sage,
              ),
            ),
          ),
        ],
      ),
    );
    if (confirmed != true) return;
    await ref.read(sessionsProvider.notifier).clear();
  }
}

/// One row inside an inset group card: title, optional aside, trailing control.
class _SettingRow extends StatelessWidget {
  const _SettingRow({
    required this.title,
    required this.subtitle,
    required this.control,
  });

  final String title;
  final String? subtitle;
  final Widget control;

  @override
  Widget build(BuildContext context) {
    final AppPalette p = AppPalette.of(context);
    final String? subtitle = this.subtitle;
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 13),
      child: Row(
        children: <Widget>[
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: <Widget>[
                Text(title, style: AppText.rowTitle.copyWith(color: p.ink)),
                if (subtitle != null) ...<Widget>[
                  const SizedBox(height: 3),
                  Text(
                    subtitle,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: AppText.meta.copyWith(color: p.inkFaint),
                  ),
                ],
              ],
            ),
          ),
          const SizedBox(width: 16),
          control,
        ],
      ),
    );
  }
}
