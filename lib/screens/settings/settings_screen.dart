import 'package:material_ui/material_ui.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../common/constants.dart';
import '../../common/tokens.dart';
import '../../providers/session_provider.dart';
import '../../providers/settings_provider.dart';
import '../../widgets/app_page_header.dart';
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
        padding: const EdgeInsets.fromLTRB(
          AppSpace.page,
          AppSpace.lg,
          AppSpace.page,
          AppSpace.dockReserve + AppSpace.lg,
        ),
        children: <Widget>[
          const AppPageHeader(
            eyebrow: 'Preferences',
            title: 'Settings',
            subtitle: 'Small, private, local.',
          ),
          const SizedBox(height: AppSpace.xl),
          const Eyebrow('Focus'),
          const SizedBox(height: AppSpace.sm),
          HairlineCard(
            padding: const EdgeInsets.symmetric(
              horizontal: AppSpace.lg,
              vertical: AppSpace.xs,
            ),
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
          const SizedBox(height: AppSpace.xl),
          const Eyebrow('Appearance'),
          const SizedBox(height: AppSpace.sm),
          HairlineCard(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: <Widget>[
                Text('Theme', style: AppText.rowTitle.copyWith(color: p.ink)),
                const SizedBox(height: AppSpace.xs),
                Text(
                  'System follows your phone.',
                  style: AppText.meta.copyWith(color: p.inkFaint),
                ),
                const SizedBox(height: AppSpace.md),
                InsetSegmented<ThemeMode>(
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
          const SizedBox(height: AppSpace.xl),
          const Eyebrow('Data'),
          const SizedBox(height: AppSpace.sm),
          HairlineCard(
            padding: const EdgeInsets.symmetric(
              horizontal: AppSpace.lg,
              vertical: AppSpace.xs,
            ),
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
          const SizedBox(height: AppSpace.xl),
          const Eyebrow('About'),
          const SizedBox(height: AppSpace.sm),
          HairlineCard(
            padding: const EdgeInsets.symmetric(
              horizontal: AppSpace.lg,
              vertical: AppSpace.xs,
            ),
            child: _SettingRow(
              title: 'Version',
              subtitle: null,
              control: Text(
                AppConstants.appVersion,
                style: AppText.meta.copyWith(color: p.inkFaint),
              ),
            ),
          ),
          const SizedBox(height: AppSpace.lg),
          Text(
            'This app does not count failures. No streaks, no red marks, '
            'no "you missed a day".',
            style: AppText.meta.copyWith(color: p.inkFaint, height: 1.6),
          ),
          const SizedBox(height: AppSpace.xxl),
          Center(
            child: Eyebrow(
              '${AppConstants.appName} — ${AppConstants.appTagline}',
              color: p.inkFaint,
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
      padding: const EdgeInsets.symmetric(vertical: AppSpace.md),
      child: Row(
        children: <Widget>[
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: <Widget>[
                Text(title, style: AppText.rowTitle.copyWith(color: p.ink)),
                if (subtitle != null) ...<Widget>[
                  const SizedBox(height: AppSpace.xs),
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
          const SizedBox(width: AppSpace.lg),
          control,
        ],
      ),
    );
  }
}
