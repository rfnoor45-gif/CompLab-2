import 'package:material_ui/material_ui.dart';

import '../../app/localization/localization.dart';
import '../../app/theme/darb_colors.dart';
import '../../app/theme/darb_icons.dart';
import '../../app/theme/darb_tokens.dart';
import '../../domain/recent_places_controller.dart';
import '../../domain/trip_draft_controller.dart';
import '../../shared/widgets/darb_message.dart';
import '../../shared/widgets/darb_name.dart';
import '../../shared/widgets/darb_page.dart';
import '../../shared/widgets/darb_row.dart';
import '../../shared/widgets/darb_sheet.dart';
import '../../shared/widgets/darb_surface.dart';
import '../../shared/widgets/measured_height.dart';
import '../../shared/widgets/route_line.dart';

/// The surface of the home sheet on phones.
class HomeSheet extends StatelessWidget {
  const HomeSheet({required this.child, super.key});

  final Widget child;

  @override
  Widget build(BuildContext context) {
    const shape = BorderRadius.vertical(top: Radius.circular(DarbRadius.xl));
    return DecoratedBox(
      decoration: BoxDecoration(
        borderRadius: shape,
        boxShadow: DarbElevation.sheet.shadows(context.colors.shadow),
      ),
      child: Material(
        color: context.colors.surface,
        borderRadius: shape,
        clipBehavior: Clip.antiAlias,
        child: child,
      ),
    );
  }
}

/// What to do next, most important first: find a destination, say where you
/// are, go on with the trip, see what is known about the road.
class HomePanel extends StatelessWidget {
  const HomePanel({
    required this.trip,
    required this.recent,
    required this.onSearch,
    required this.onOpenTrip,
    required this.onOpenReports,
    required this.onHeaderHeight,
    this.scroll,
    super.key,
  });

  /// From the sheet that holds the panel. Without one the panel can't be
  /// dragged and takes only the height it needs.
  final ScrollController? scroll;

  /// Reports the height of the part that never scrolls away.
  final ValueChanged<double> onHeaderHeight;

  final TripDraftController trip;
  final RecentPlacesController recent;
  final ValueChanged<TripStop> onSearch;
  final VoidCallback onOpenTrip;
  final VoidCallback onOpenReports;

  /// As many recent places as can be taken in at a glance.
  static const int _maxRecent = 4;

  @override
  Widget build(BuildContext context) => CustomScrollView(
    controller: scroll,
    shrinkWrap: scroll == null,
    slivers: [
      PinnedHeaderSliver(
        child: MeasuredHeight(
          onChanged: onHeaderHeight,
          child: ColoredBox(
            color: context.colors.surface,
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                SizedBox(
                  height: scroll == null ? DarbSpace.lg : DarbSpace.xl,
                  child: scroll == null
                      ? null
                      : const Center(child: DarbGrabber()),
                ),
                Padding(
                  padding: const EdgeInsets.fromLTRB(
                    DarbSpace.lg,
                    0,
                    DarbSpace.lg,
                    DarbSpace.sm,
                  ),
                  child: _SearchBar(
                    onTap: () => onSearch(TripStop.destination),
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
      SliverToBoxAdapter(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            ListenableBuilder(
              listenable: trip,
              builder: (context, _) => trip.destination == null
                  ? _startingPoint(context)
                  : _TripCard(trip: trip, onTap: onOpenTrip),
            ),
            _heading(context.l10n.recentTitle),
            ListenableBuilder(
              listenable: recent,
              builder: (context, _) => _recent(context),
            ),
            _heading(context.l10n.roadTitle),
            _road(context),
            const SizedBox(height: DarbSpace.lg),
          ],
        ),
      ),
    ],
  );

  Widget _heading(String title) => Padding(
    padding: const EdgeInsets.fromLTRB(
      DarbSpace.lg,
      DarbSpace.lg,
      DarbSpace.lg,
      DarbSpace.xs,
    ),
    child: DarbHeading(title),
  );

  Widget _startingPoint(BuildContext context) {
    final l10n = context.l10n;
    final origin = trip.origin;
    return DarbRow(
      icon: origin == null ? DarbIcons.gpsSlash : DarbIcons.mapPinFill,
      title: origin ?? l10n.startTitle,
      titleIsName: origin != null,
      subtitle: origin == null ? l10n.startUnknown : l10n.startTitle,
      action: origin == null ? l10n.startSet : l10n.startChange,
      onTap: () => onSearch(TripStop.origin),
    );
  }

  Widget _recent(BuildContext context) {
    final l10n = context.l10n;
    if (recent.items.isEmpty) {
      return DarbEmptyState(
        icon: DarbIcons.clockCounterClockwise,
        title: l10n.recentEmptyTitle,
        body: recent.isAllowed ? l10n.recentEmptyBody : l10n.recentOffBody,
      );
    }
    return DarbRows(
      indent: DarbRows.iconIndent,
      children: [
        for (final name in recent.items.take(_maxRecent))
          DarbRow(
            icon: DarbIcons.clockCounterClockwise,
            title: name,
            titleIsName: true,
            onTap: () {
              reportIfUnsaved(context, recent.add(name));
              trip.setStop(TripStop.destination, name);
            },
          ),
      ],
    );
  }

  Widget _road(BuildContext context) {
    final l10n = context.l10n;
    return DarbRow(
      icon: DarbIcons.trafficCone,
      title: l10n.roadEmptyTitle,
      subtitle: l10n.roadEmptyBody,
      onTap: onOpenReports,
      opensMore: true,
    );
  }
}

/// The heaviest thing on the screen, because it is why people open DARB. Opens
/// the search screen.
class _SearchBar extends StatelessWidget {
  const _SearchBar({required this.onTap});

  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final c = context.colors;
    return DarbPressable(
      child: Material(
        color: c.solid,
        borderRadius: const BorderRadius.all(Radius.circular(DarbRadius.md)),
        clipBehavior: Clip.antiAlias,
        child: MergeSemantics(
          child: Semantics(
            button: true,
            child: InkWell(
              onTap: onTap,
              child: ConstrainedBox(
                constraints: const BoxConstraints(
                  minHeight: DarbSize.touch + DarbSpace.xs,
                ),
                child: Padding(
                  padding: const EdgeInsets.symmetric(
                    horizontal: DarbSpace.lg,
                    vertical: DarbSpace.sm,
                  ),
                  child: Row(
                    children: [
                      Icon(DarbIcons.magnifyingGlass, color: c.onSolid),
                      const SizedBox(width: DarbSpace.md),
                      Expanded(
                        child: Text(
                          context.l10n.searchOpen,
                          style: Theme.of(context).textTheme.titleLarge!
                              .copyWith(color: c.onSolid),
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
    );
  }
}

/// The trip at a glance. The whole card opens it.
class _TripCard extends StatelessWidget {
  const _TripCard({required this.trip, required this.onTap});

  final TripDraftController trip;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final c = context.colors;
    final text = Theme.of(context).textTheme;
    final origin = trip.origin;
    Widget line(Widget child) => Expanded(
      child: Align(alignment: AlignmentDirectional.centerStart, child: child),
    );

    return Padding(
      padding: const EdgeInsets.fromLTRB(
        DarbSpace.lg,
        DarbSpace.sm,
        DarbSpace.lg,
        DarbSpace.sm,
      ),
      child: DarbPressable(
        child: DarbSurface(
          colour: c.field,
          radius: DarbRadius.md,
          child: MergeSemantics(
            child: Semantics(
              button: true,
              label: l10n.tripOpen,
              child: InkWell(
                onTap: onTap,
                child: Padding(
                  padding: const EdgeInsets.all(DarbSpace.lg),
                  child: IntrinsicHeight(
                    child: Row(
                      children: [
                        const RouteLine(),
                        const SizedBox(width: DarbSpace.lg),
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.stretch,
                            spacing: DarbSpace.sm,
                            children: [
                              line(
                                origin == null
                                    ? Text(
                                        l10n.startUnset,
                                        style: text.bodyMedium,
                                      )
                                    : DarbName(
                                        origin,
                                        maxLines: 1,
                                        style: text.bodyMedium,
                                      ),
                              ),
                              line(
                                DarbName(
                                  trip.destination!,
                                  maxLines: 1,
                                  style: text.titleMedium,
                                ),
                              ),
                            ],
                          ),
                        ),
                        const SizedBox(width: DarbSpace.sm),
                        Icon(
                          DarbIcons.caretRight,
                          size: DarbSize.iconSmall,
                          color: c.inkMuted,
                        ),
                      ],
                    ),
                  ),
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}
