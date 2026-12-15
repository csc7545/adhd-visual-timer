import 'package:material_ui/material_ui.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../common/constants.dart';
import '../../providers/session_provider.dart';
import '../../providers/settings_provider.dart';

/// Screen 3. Deliberately small: sound, haptics, screen, theme, local data.
class SettingsScreen extends ConsumerWidget {
  const SettingsScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final AppSettings settings = ref.watch(settingsProvider);
    final SettingsNotifier notifier = ref.read(settingsProvider.notifier);
    final ThemeData theme = Theme.of(context);

    return SafeArea(
      child: ListView(
        padding: const EdgeInsets.fromLTRB(20, 20, 20, 28),
        children: <Widget>[
          Text('Settings', style: theme.textTheme.headlineSmall),
          const SizedBox(height: 16),
          const _SectionLabel('Focus'),
          SwitchListTile(
            contentPadding: EdgeInsets.zero,
            value: settings.haptics,
            onChanged: notifier.setHaptics,
            title: const Text('Gentle haptics'),
            subtitle: const Text('A soft tap when a block is done.'),
          ),
          SwitchListTile(
            contentPadding: EdgeInsets.zero,
            value: settings.keepScreenOn,
            onChanged: notifier.setKeepScreenOn,
            title: const Text('Keep screen on while focusing'),
            subtitle: const Text('Handy on a desk stand. Saves battery when off.'),
          ),
          const SizedBox(height: 16),
          const _SectionLabel('Appearance'),
          const SizedBox(height: 8),
          Wrap(
            spacing: 8,
            runSpacing: 8,
            children: <Widget>[
              for (final ThemeMode mode in ThemeMode.values)
                ChoiceChip(
                  label: Text(_themeLabel(mode)),
                  selected: settings.themeMode == mode,
                  onSelected: (_) => notifier.setThemeMode(mode),
                ),
            ],
          ),
          const SizedBox(height: 24),
          const _SectionLabel('Data'),
          ListTile(
            contentPadding: EdgeInsets.zero,
            title: const Text('Clear focus history'),
            subtitle: const Text('Stored only on this device.'),
            trailing: const Icon(Icons.delete_outline),
            onTap: () => _confirmClear(context, ref),
          ),
          const SizedBox(height: 16),
          const _SectionLabel('About'),
          const ListTile(
            contentPadding: EdgeInsets.zero,
            title: Text('Version'),
            trailing: Text(AppConstants.appVersion),
          ),
          Padding(
            padding: const EdgeInsets.only(top: 8),
            child: Text(
              'This app does not count failures. No streaks, no red marks, '
              'no "you missed a day".',
              style: theme.textTheme.bodySmall?.copyWith(
                color: theme.colorScheme.onSurface.withAlpha(150),
              ),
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
        return 'OLED dark';
    }
  }

  Future<void> _confirmClear(BuildContext context, WidgetRef ref) async {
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
            child: const Text('Cancel'),
          ),
          FilledButton(
            onPressed: () => Navigator.of(dialogContext).pop(true),
            child: const Text('Clear'),
          ),
        ],
      ),
    );
    if (confirmed != true) return;
    await ref.read(sessionsProvider.notifier).clear();
  }
}

class _SectionLabel extends StatelessWidget {
  const _SectionLabel(this.text);

  final String text;

  @override
  Widget build(BuildContext context) {
    final ThemeData theme = Theme.of(context);
    return Text(
      text.toUpperCase(),
      style: theme.textTheme.labelSmall?.copyWith(
        letterSpacing: 1.4,
        color: theme.colorScheme.onSurface.withAlpha(130),
      ),
    );
  }
}
