import 'package:material_ui/material_ui.dart';

import '../../app/localization/localization.dart';
import '../../app/theme/darb_colors.dart';
import '../../app/theme/darb_icons.dart';
import '../../app/theme/darb_tokens.dart';
import '../../domain/recent_places_controller.dart';
import '../../domain/trip_draft_controller.dart';
import '../../shared/widgets/darb_button.dart';
import '../../shared/widgets/darb_message.dart';
import '../../shared/widgets/darb_name.dart';
import '../../shared/widgets/darb_page.dart';
import '../../shared/widgets/darb_row.dart';
import '../../shared/widgets/darb_sheet.dart';
import '../../shared/widgets/darb_surface.dart';
import '../../shared/widgets/route_line.dart';

/// Where a trip is set up, from top to bottom in the order it happens: two
/// stops, the next step, the routes, and places to choose from.
class TripScreen extends StatelessWidget {
  const TripScreen({
    required this.trip,
    required this.recent,
    required this.onPick,
    super.key,
  });

  final TripDraftController trip;
  final RecentPlacesController recent;

  /// Opens search for one end of the trip.
  final ValueChanged<TripStop> onPick;

  @override
  Widget build(BuildContext context) => ListenableBuilder(
    listenable: Listenable.merge([trip, recent]),
    builder: (context, _) {
      final l10n = context.l10n;
      return DarbPage(
        title: l10n.tripTitle,
        action: trip.isEmpty
            ? null
            : DarbButton.quiet(
                label: l10n.tripClear,
                spokenLabel: l10n.tripClearLabel,
                onPressed: trip.clear,
                compact: true,
              ),
        children: [
          DarbSurface(
            child: _Stops(trip: trip, onPick: onPick),
          ),
          const SizedBox(height: DarbSpace.md),
          _nextStep(context),
          DarbSection(
            title: l10n.tripRoutes,
            // Phase 04 lists the calculated routes here.
            child: DarbGroup(
              children: [
                DarbEmptyState(
                  icon: DarbIcons.path,
                  title: l10n.tripRoutesEmpty,
                  body: l10n.tripRoutesBody,
                ),
              ],
            ),
          ),
          DarbSection(
            title: l10n.recentTitle,
            hint: recent.items.isEmpty ? null : _recentHint(l10n),
            child: _recent(context),
          ),
        ],
      );
    },
  );

  /// One button that always names what comes next.
  Widget _nextStep(BuildContext context) {
    final l10n = context.l10n;
    if (trip.isComplete) {
      return DarbButton.primary(
        label: l10n.tripPlanRoute,
        onPressed: () => _showReady(context),
      );
    }
    final stop = trip.nextStop;
    return DarbButton.primary(
      label: switch (stop) {
        TripStop.origin => l10n.tripOriginEmpty,
        TripStop.destination => l10n.tripDestinationEmpty,
      },
      onPressed: () => onPick(stop),
    );
  }

  /// Phase 04 replaces this sheet with the calculated routes.
  Future<void> _showReady(BuildContext context) => showDarbSheet<void>(
    context,
    title: context.l10n.tripReadyTitle,
    builder: (context) {
      final l10n = context.l10n;
      return DarbSheetBody(
        children: [
          const SizedBox(height: DarbSpace.sm),
          for (final (label, name) in [
            (l10n.tripFrom, trip.origin!),
            (l10n.tripTo, trip.destination!),
          ]) ...[
            _FullName(label: label, name: name),
            const SizedBox(height: DarbSpace.lg),
          ],
          DarbNotice(body: l10n.tripReadyBody),
          const SizedBox(height: DarbSpace.lg),
          DarbButton.secondary(
            label: l10n.close,
            onPressed: () => Navigator.of(context).pop(),
          ),
        ],
      );
    },
  );

  /// A tap on a recent place fills the stop that is asked for next.
  String _recentHint(AppLocalizations l10n) => trip.isComplete
      ? l10n.tripRecentChange
      : switch (trip.nextStop) {
          TripStop.origin => l10n.tripRecentOrigin,
          TripStop.destination => l10n.tripRecentDestination,
        };

  Widget _recent(BuildContext context) {
    final l10n = context.l10n;
    if (recent.items.isEmpty) {
      return DarbGroup(
        children: [
          DarbEmptyState(
            icon: DarbIcons.clockCounterClockwise,
            title: l10n.recentEmptyTitle,
            body: recent.isAllowed ? l10n.recentEmptyBody : l10n.recentOffBody,
          ),
        ],
      );
    }
    return DarbGroup(
      indent: DarbRows.iconIndent,
      children: [
        for (final name in recent.items)
          DarbRow(
            icon: DarbIcons.clockCounterClockwise,
            title: name,
            titleIsName: true,
            onTap: () {
              trip.setStop(trip.nextStop, name);
              reportIfUnsaved(context, recent.add(name));
            },
          ),
      ],
    );
  }
}

/// The two stops, the road between them, and the control that swaps them.
class _Stops extends StatefulWidget {
  const _Stops({required this.trip, required this.onPick});

  final TripDraftController trip;
  final ValueChanged<TripStop> onPick;

  @override
  State<_Stops> createState() => _StopsState();
}

class _StopsState extends State<_Stops> {
  int _halfTurns = 0;

  void _swap() {
    setState(() => _halfTurns++);
    widget.trip.swap();
  }

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final trip = widget.trip;
    final origin = _Stop(
      label: l10n.tripFrom,
      name: trip.origin,
      emptyText: l10n.tripOriginEmpty,
      onTap: () => widget.onPick(TripStop.origin),
    );
    final destination = _Stop(
      label: l10n.tripTo,
      name: trip.destination,
      emptyText: l10n.tripDestinationEmpty,
      onTap: () => widget.onPick(TripStop.destination),
    );
    final swap = AnimatedRotation(
      turns: _halfTurns / 2,
      duration: context.motion(DarbMotion.standard),
      curve: DarbMotion.curve,
      child: DarbIconButton(
        icon: DarbIcons.arrowsDownUp,
        label: l10n.tripSwap,
        onPressed: trip.isEmpty ? null : _swap,
        outlined: true,
      ),
    );

    // Large text needs the full width, so the control moves between the stops.
    if (context.stacksForText) {
      return Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          origin,
          Center(child: swap),
          destination,
        ],
      );
    }
    return IntrinsicHeight(
      child: Row(
        children: [
          const SizedBox(width: DarbSpace.lg),
          const RouteLine(),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                // Equal heights, so that the road meets the middle of each.
                Expanded(child: origin),
                const Padding(
                  padding: EdgeInsetsDirectional.only(start: DarbSpace.lg),
                  child: Divider(),
                ),
                Expanded(child: destination),
              ],
            ),
          ),
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: DarbSpace.md),
            child: swap,
          ),
        ],
      ),
    );
  }
}

class _Stop extends StatelessWidget {
  const _Stop({
    required this.label,
    required this.name,
    required this.emptyText,
    required this.onTap,
  });

  final String label;
  final String? name;
  final String emptyText;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final text = Theme.of(context).textTheme;
    final name = this.name;
    return MergeSemantics(
      child: Semantics(
        button: true,
        child: InkWell(
          onTap: onTap,
          child: ConstrainedBox(
            constraints: const BoxConstraints(minHeight: 76),
            child: Padding(
              padding: const EdgeInsets.symmetric(
                horizontal: DarbSpace.lg,
                vertical: DarbSpace.md,
              ),
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  Text(label, style: text.bodySmall),
                  if (name == null)
                    Text(
                      emptyText,
                      style: text.bodyLarge!.copyWith(
                        color: context.colors.inkMuted,
                      ),
                    )
                  else
                    DarbName(name, style: text.titleMedium),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}

/// A stop with its name in full, however long.
class _FullName extends StatelessWidget {
  const _FullName({required this.label, required this.name});

  final String label;
  final String name;

  @override
  Widget build(BuildContext context) {
    final text = Theme.of(context).textTheme;
    return MergeSemantics(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Text(label, style: text.bodySmall),
          DarbName(name, maxLines: null, style: text.titleMedium),
        ],
      ),
    );
  }
}
