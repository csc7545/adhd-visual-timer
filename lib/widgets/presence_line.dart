import 'package:material_ui/material_ui.dart';

import '../common/tokens.dart';
import '../providers/presence_provider.dart';
import 'atoms.dart';

/// One quiet line under the disk: a small sage dot and how many people are
/// focusing at the same time.
///
/// There is no name, no avatar, no chat and no counter to beat — the whole
/// widget exists to say "somebody else is at their desk too", and then to shut
/// up. While a block runs the dot and the sentence sharpen slightly, because
/// now you are one of the dots.
class PresenceLine extends StatelessWidget {
  const PresenceLine({super.key, required this.presence, this.active = false});

  /// Null until the room answers; the line keeps its height either way so the
  /// disk never shifts by a pixel when the number arrives.
  final Presence? presence;

  /// True while a block is in flight — this phone is counted and looks present.
  final bool active;

  @override
  Widget build(BuildContext context) {
    final AppPalette p = AppPalette.of(context);
    final Presence? presence = this.presence;

    return ConstrainedBox(
      // The slot is reserved so the disk never shifts when the room answers, but
      // it can grow if the reader turns text up.
      constraints: const BoxConstraints(minHeight: AppSpace.lg),
      child: presence == null
          ? const SizedBox(height: AppSpace.lg)
          : Center(
              child: Semantics(
                container: true,
                label: 'Body doubling. ${presence.sentence}.',
                child: ExcludeSemantics(
                  child: Row(
                    mainAxisSize: MainAxisSize.min,
                    children: <Widget>[
                      AppDot(
                        size: 6,
                        color: active ? p.sage : p.sageWash(45),
                      ),
                      const SizedBox(width: AppSpace.sm),
                      Text(
                        presence.sentence,
                        style: AppText.meta.copyWith(
                          color: active ? p.sage : p.inkMuted,
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ),
    );
  }
}
