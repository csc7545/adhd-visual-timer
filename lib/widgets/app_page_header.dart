import 'package:material_ui/material_ui.dart';

import '../common/tokens.dart';
import 'hairline_card.dart';

/// The top of every page, in one widget.
///
/// Timer, History and Settings all put this first, inside the same
/// [AppSpace.page] horizontal padding and [AppSpace.lg] top padding, so the
/// eyebrow, the title and the subtitle land on exactly the same pixels
/// whichever tab is open. A page that wants no subtitle still keeps the rhythm:
/// [trailing] sits on the eyebrow line instead of under the title.
class AppPageHeader extends StatelessWidget {
  const AppPageHeader({
    super.key,
    required this.eyebrow,
    required this.title,
    this.subtitle,
    this.trailing,
  });

  /// Small uppercase kicker: `TIMER`, `HISTORY`, `PREFERENCES`.
  final String eyebrow;

  /// The editorial page title: `Right now`, `Your focus`, `Settings`.
  final String title;

  /// One line of plain copy under the title. Never more than one line at 390 px.
  final String? subtitle;

  /// Optional value on the eyebrow line, e.g. `60 MIN TODAY`.
  final Widget? trailing;

  @override
  Widget build(BuildContext context) {
    final AppPalette p = AppPalette.of(context);
    final String? subtitle = this.subtitle;
    final Widget? trailing = this.trailing;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: <Widget>[
        Row(
          children: <Widget>[
            Eyebrow(eyebrow, color: p.inkMuted),
            if (trailing != null) ...<Widget>[
              const SizedBox(width: AppSpace.md),
              Expanded(
                child: Align(
                  alignment: Alignment.centerRight,
                  child: trailing,
                ),
              ),
            ],
          ],
        ),
        const SizedBox(height: AppSpace.sm),
        Text(
          title,
          maxLines: 1,
          overflow: TextOverflow.ellipsis,
          style: AppText.screenTitle.copyWith(color: p.ink),
        ),
        if (subtitle != null) ...<Widget>[
          const SizedBox(height: AppSpace.xs),
          Text(
            subtitle,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: AppText.body.copyWith(color: p.inkMuted),
          ),
        ],
      ],
    );
  }
}
