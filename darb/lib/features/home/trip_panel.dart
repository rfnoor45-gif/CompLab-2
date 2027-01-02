import 'package:material_ui/material_ui.dart';

import '../../app/localization/localization.dart';
import '../../app/theme/darb_colors.dart';
import '../../app/theme/darb_tokens.dart';
import '../../shared/widgets/darb_button.dart';
import '../../shared/widgets/darb_message.dart';
import '../../shared/widgets/darb_name.dart';
import '../../shared/widgets/darb_surface.dart';
import '../../shared/widgets/route_line.dart';
import '../navigation/trip_draft_controller.dart';
import '../search/recent_searches_controller.dart';

/// The trip at a glance, or the way to start one.
class TripPanel extends StatelessWidget {
  const TripPanel({
    required this.trip,
    required this.recent,
    required this.onSearch,
    required this.onOpenTrip,
    super.key,
  });

  final TripDraftController trip;
  final RecentSearchesController recent;
  final VoidCallback onSearch;
  final VoidCallback onOpenTrip;

  @override
  Widget build(BuildContext context) => ListenableBuilder(
    listenable: Listenable.merge([trip, recent]),
    builder: (context, _) {
      final hasDestination = trip.destination != null;
      final names = recent.items;
      return AnimatedSize(
        duration: context.motion(DarbMotion.standard),
        curve: DarbMotion.curve,
        alignment: Alignment.topCenter,
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Padding(
              padding: const EdgeInsets.all(DarbSpace.lg),
              child: hasDestination ? _summary(context) : _invitation(context),
            ),
            if (!hasDestination && names.isNotEmpty)
              _RecentNames(
                names: names,
                onChosen: (name) {
                  reportIfUnsaved(context, recent.add(name));
                  trip.setDestination(name);
                },
              ),
          ],
        ),
      );
    },
  );

  Widget _invitation(BuildContext context) {
    final l10n = context.l10n;
    final text = Theme.of(context).textTheme;
    return _WithAction(
      action: DarbButton.primary(
        label: l10n.homePlanAction,
        spokenLabel: l10n.homePlanTitle,
        onPressed: onOpenTrip,
        compact: true,
      ),
      child: MergeSemantics(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(l10n.homePlanTitle, style: text.titleLarge),
            Text(l10n.homePlanBody, style: text.bodyMedium),
          ],
        ),
      ),
    );
  }

  Widget _summary(BuildContext context) {
    final l10n = context.l10n;
    final text = Theme.of(context).textTheme;
    final origin = trip.origin;
    return _WithAction(
      action: DarbButton.primary(
        label: l10n.homeOpenTrip,
        spokenLabel: l10n.homeOpenTripLabel,
        onPressed: onOpenTrip,
        compact: true,
      ),
      child: IntrinsicHeight(
        child: Row(
          children: [
            const RouteLine(),
            const SizedBox(width: DarbSpace.md),
            Expanded(
              child: MergeSemantics(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    Expanded(
                      child: Align(
                        alignment: AlignmentDirectional.centerStart,
                        child: origin == null
                            ? Text(l10n.homeFromUnset, style: text.bodyMedium)
                            : DarbName(
                                origin,
                                maxLines: 1,
                                style: text.bodyMedium,
                              ),
                      ),
                    ),
                    Expanded(
                      child: Align(
                        alignment: AlignmentDirectional.centerStart,
                        child: DarbName(
                          trip.destination!,
                          maxLines: 1,
                          style: text.titleMedium,
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

/// Text with its action at the end of the line, or below it when the text is
/// set too large to share.
class _WithAction extends StatelessWidget {
  const _WithAction({required this.child, required this.action});

  final Widget child;
  final Widget action;

  @override
  Widget build(BuildContext context) => context.stacksForText
      ? Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            child,
            const SizedBox(height: DarbSpace.md),
            action,
          ],
        )
      : Row(
          children: [
            Expanded(child: child),
            const SizedBox(width: DarbSpace.md),
            action,
          ],
        );
}

/// Recent places in one line that scrolls sideways. One tap makes a place the
/// destination.
class _RecentNames extends StatelessWidget {
  const _RecentNames({required this.names, required this.onChosen});

  final List<String> names;
  final ValueChanged<String> onChosen;

  @override
  Widget build(BuildContext context) => SingleChildScrollView(
    scrollDirection: Axis.horizontal,
    padding: const EdgeInsets.fromLTRB(
      DarbSpace.lg,
      0,
      DarbSpace.lg,
      DarbSpace.md,
    ),
    child: Row(
      spacing: DarbSpace.sm,
      children: [
        for (final name in names)
          DarbPressable(
            child: Semantics(
              button: true,
              child: DarbSurface(
                colour: context.colors.field,
                radius: DarbRadius.md,
                child: InkWell(
                  onTap: () => onChosen(name),
                  child: ConstrainedBox(
                    constraints: const BoxConstraints(
                      minHeight: DarbSize.touchCompact,
                      minWidth: DarbSize.touchCompact,
                      maxWidth: 220,
                    ),
                    child: Padding(
                      padding: const EdgeInsets.symmetric(
                        horizontal: DarbSpace.md,
                      ),
                      child: Row(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          Icon(
                            Icons.history_rounded,
                            size: DarbSize.iconSmall,
                            color: context.colors.inkMuted,
                          ),
                          const SizedBox(width: DarbSpace.sm),
                          Flexible(
                            child: DarbName(
                              name,
                              maxLines: 1,
                              style: Theme.of(context).textTheme.titleSmall,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                ),
              ),
            ),
          ),
      ],
    ),
  );
}
