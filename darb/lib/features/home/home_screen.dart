import 'package:material_ui/material_ui.dart';

import '../../app/localization/localization.dart';
import '../../app/theme/darb_colors.dart';
import '../../app/theme/darb_tokens.dart';
import '../../shared/widgets/darb_button.dart';
import '../../shared/widgets/darb_mark.dart';
import '../map/map_surface.dart';
import '../navigation/trip_draft_controller.dart';

/// The map workspace: the map, the way into search, and the current trip.
class HomeScreen extends StatelessWidget {
  const HomeScreen({
    required this.map,
    required this.trip,
    required this.onSearch,
    required this.onOpenTrip,
    super.key,
  });

  final MapSurface map;
  final TripDraftController trip;
  final VoidCallback onSearch;
  final VoidCallback onOpenTrip;

  @override
  Widget build(BuildContext context) => Scaffold(
    body: LayoutBuilder(
      builder: (context, constraints) {
        final search = _SearchEntry(onTap: onSearch);
        final panel = _TripPanel(trip: trip, onOpenTrip: onOpenTrip);
        return constraints.maxWidth >= DarbBreakpoint.rail
            ? _wide(context, search, panel)
            : _narrow(context, search, panel);
      },
    ),
  );

  Widget _narrow(BuildContext context, Widget search, Widget panel) {
    final searchHeight = _SearchEntry.heightFor(context);
    final top =
        MediaQuery.paddingOf(context).top + searchHeight + DarbSpace.md * 2;
    return Column(
      children: [
        Expanded(
          child: Stack(
            fit: StackFit.expand,
            children: [
              map.build(context, obscured: EdgeInsets.only(top: top)),
              Align(
                alignment: Alignment.topCenter,
                child: SafeArea(
                  bottom: false,
                  child: Padding(
                    padding: const EdgeInsets.all(DarbSpace.md),
                    child: search,
                  ),
                ),
              ),
            ],
          ),
        ),
        panel,
      ],
    );
  }

  Widget _wide(BuildContext context, Widget search, Widget panel) => Row(
    children: [
      SizedBox(
        width: DarbSize.sidePanelWidth,
        child: SafeArea(
          child: Column(
            children: [
              Padding(
                padding: const EdgeInsets.all(DarbSpace.md),
                child: search,
              ),
              Expanded(
                child: Align(
                  alignment: Alignment.bottomCenter,
                  child: SingleChildScrollView(reverse: true, child: panel),
                ),
              ),
            ],
          ),
        ),
      ),
      const VerticalDivider(),
      Expanded(child: map.build(context, obscured: EdgeInsets.zero)),
    ],
  );
}

/// Looks like a search field and opens the search screen.
class _SearchEntry extends StatelessWidget {
  const _SearchEntry({required this.onTap});

  final VoidCallback onTap;

  /// The map needs this before layout to keep clear of the entry.
  static double heightFor(BuildContext context) {
    final style = Theme.of(context).textTheme.titleMedium!;
    final line =
        MediaQuery.textScalerOf(context).scale(style.fontSize!) * style.height!;
    return line + DarbSpace.lg * 2;
  }

  @override
  Widget build(BuildContext context) {
    final c = context.colors;
    return Semantics(
      button: true,
      child: SizedBox(
        height: heightFor(context),
        child: Material(
          color: c.surface,
          shape: RoundedRectangleBorder(
            side: BorderSide(color: c.outline),
            borderRadius: const BorderRadius.all(
              Radius.circular(DarbRadius.control),
            ),
          ),
          clipBehavior: Clip.antiAlias,
          child: InkWell(
            onTap: onTap,
            child: Padding(
              padding: const EdgeInsets.symmetric(horizontal: DarbSpace.lg),
              child: Row(
                children: [
                  const ExcludeSemantics(child: DarbMark(size: 28)),
                  const SizedBox(width: DarbSpace.md),
                  Expanded(
                    child: Text(
                      context.l10n.searchOpen,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: Theme.of(context).textTheme.titleMedium,
                    ),
                  ),
                  Icon(Icons.search_sharp, color: c.inkMuted),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}

class _TripPanel extends StatelessWidget {
  const _TripPanel({required this.trip, required this.onOpenTrip});

  final TripDraftController trip;
  final VoidCallback onOpenTrip;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final text = Theme.of(context).textTheme;
    return DecoratedBox(
      decoration: BoxDecoration(
        color: context.colors.surface,
        border: Border(top: BorderSide(color: context.colors.line)),
      ),
      child: Padding(
        padding: const EdgeInsets.all(DarbSpace.lg),
        child: ListenableBuilder(
          listenable: trip,
          builder: (context, _) {
            final destination = trip.destination;
            return Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              mainAxisSize: MainAxisSize.min,
              children: [
                if (destination == null)
                  Text(l10n.homeNoDestination, style: text.titleMedium)
                else
                  MergeSemantics(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(l10n.homeDestination, style: text.labelMedium),
                        Text(
                          destination,
                          maxLines: 2,
                          overflow: TextOverflow.ellipsis,
                          style: text.titleLarge,
                        ),
                      ],
                    ),
                  ),
                const SizedBox(height: DarbSpace.md),
                DarbButton.sign(
                  label: destination == null
                      ? l10n.homePlanTrip
                      : l10n.homeOpenTrip,
                  onPressed: onOpenTrip,
                ),
              ],
            );
          },
        ),
      ),
    );
  }
}
