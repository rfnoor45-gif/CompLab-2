import 'package:material_ui/material_ui.dart';

import '../../app/localization/localization.dart';
import '../../app/theme/darb_colors.dart';
import '../../app/theme/darb_tokens.dart';
import '../../shared/widgets/darb_button.dart';
import '../../shared/widgets/darb_list.dart';
import '../../shared/widgets/darb_message.dart';
import '../../shared/widgets/darb_name.dart';
import '../../shared/widgets/darb_page.dart';
import '../../shared/widgets/darb_sheet.dart';
import '../../shared/widgets/darb_status.dart';
import '../../shared/widgets/darb_surface.dart';
import '../../shared/widgets/route_line.dart';
import '../search/recent_searches_controller.dart';
import 'trip_draft_controller.dart';

/// Where a trip is set up. Phase 04 adds routes below the two stops.
class TripScreen extends StatelessWidget {
  const TripScreen({
    required this.trip,
    required this.recent,
    required this.onPickOrigin,
    required this.onPickDestination,
    super.key,
  });

  final TripDraftController trip;
  final RecentSearchesController recent;
  final VoidCallback onPickOrigin;
  final VoidCallback onPickDestination;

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
            child: Padding(
              padding: const EdgeInsets.all(DarbSpace.lg),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  _Stops(
                    trip: trip,
                    onPickOrigin: onPickOrigin,
                    onPickDestination: onPickDestination,
                  ),
                  const SizedBox(height: DarbSpace.lg),
                  _nextStep(context),
                  if (_isComplete) ...[
                    const SizedBox(height: DarbSpace.md),
                    Text(
                      l10n.tripPending,
                      textAlign: TextAlign.center,
                      style: Theme.of(context).textTheme.bodySmall,
                    ),
                  ],
                ],
              ),
            ),
          ),
          DarbSection(title: l10n.recentTitle, child: _recent(context)),
        ],
      );
    },
  );

  bool get _isComplete => trip.origin != null && trip.destination != null;

  /// One button that always names what comes next.
  Widget _nextStep(BuildContext context) {
    final l10n = context.l10n;
    if (trip.destination == null) {
      return DarbButton.primary(
        label: l10n.tripDestinationEmpty,
        onPressed: onPickDestination,
      );
    }
    if (trip.origin == null) {
      return DarbButton.primary(
        label: l10n.tripOriginEmpty,
        onPressed: onPickOrigin,
      );
    }
    return DarbButton.primary(
      label: l10n.tripPlanRoute,
      icon: Icons.alt_route_rounded,
      onPressed: () => _showReady(context),
    );
  }

  /// Phase 04 replaces this sheet with the calculated routes.
  Future<void> _showReady(BuildContext context) => showDarbSheet<void>(
    context,
    title: context.l10n.tripReadyTitle,
    builder: (context) {
      final l10n = context.l10n;
      return Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          const SizedBox(height: DarbSpace.sm),
          DarbGroup(
            children: [
              for (final (label, name) in [
                (l10n.tripFrom, trip.origin!),
                (l10n.tripTo, trip.destination!),
              ])
                _FullName(label: label, name: name),
            ],
          ),
          const SizedBox(height: DarbSpace.lg),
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

  Widget _recent(BuildContext context) {
    final l10n = context.l10n;
    if (recent.items.isEmpty) {
      return DarbEmptyState(
        icon: Icons.history_rounded,
        title: l10n.recentEmptyTitle,
        body: recent.isAllowed ? l10n.recentEmptyBody : l10n.recentOffBody,
      );
    }
    return DarbGroup(
      children: [
        for (final name in recent.items)
          DarbRow(
            leading: const DarbIconTile(icon: Icons.history_rounded),
            title: name,
            titleIsName: true,
            onTap: () {
              reportIfUnsaved(context, recent.add(name));
              trip.setDestination(name);
            },
          ),
      ],
    );
  }
}

/// The two stops, the road between them, and the control that swaps them.
class _Stops extends StatefulWidget {
  const _Stops({
    required this.trip,
    required this.onPickOrigin,
    required this.onPickDestination,
  });

  final TripDraftController trip;
  final VoidCallback onPickOrigin;
  final VoidCallback onPickDestination;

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
    final origin = _StopField(
      label: l10n.tripFrom,
      name: trip.origin,
      emptyText: l10n.tripOriginEmpty,
      onTap: widget.onPickOrigin,
    );
    final destination = _StopField(
      label: l10n.tripTo,
      name: trip.destination,
      emptyText: l10n.tripDestinationEmpty,
      onTap: widget.onPickDestination,
    );
    final swap = AnimatedRotation(
      turns: _halfTurns / 2,
      duration: context.motion(DarbMotion.standard),
      curve: DarbMotion.curve,
      child: DarbIconButton(
        icon: Icons.swap_vert_rounded,
        label: l10n.tripSwap,
        onPressed: trip.isEmpty ? null : _swap,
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
          const RouteLine(),
          const SizedBox(width: DarbSpace.md),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                // Equal heights, so that the road meets the middle of each.
                Expanded(child: origin),
                const SizedBox(height: DarbSpace.sm),
                Expanded(child: destination),
              ],
            ),
          ),
          const SizedBox(width: DarbSpace.xs),
          swap,
        ],
      ),
    );
  }
}

class _StopField extends StatelessWidget {
  const _StopField({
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
    return MergeSemantics(
      child: Semantics(
        button: true,
        child: DarbSurface(
          colour: context.colors.field,
          radius: DarbRadius.md,
          child: InkWell(
            onTap: onTap,
            child: ConstrainedBox(
              constraints: const BoxConstraints(minHeight: 64),
              child: Padding(
                padding: const EdgeInsets.symmetric(
                  horizontal: DarbSpace.md,
                  vertical: DarbSpace.sm,
                ),
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    Text(label, style: text.labelSmall),
                    if (name == null)
                      Text(
                        emptyText,
                        style: text.bodyLarge!.copyWith(
                          color: context.colors.inkMuted,
                        ),
                      )
                    else
                      DarbName(name!, style: text.titleMedium),
                  ],
                ),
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
      child: ColoredBox(
        color: context.colors.field,
        child: Padding(
          padding: const EdgeInsets.all(DarbSpace.md),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Text(label, style: text.labelSmall),
              DarbName(name, maxLines: 12, style: text.titleSmall),
            ],
          ),
        ),
      ),
    );
  }
}
