import 'package:material_ui/material_ui.dart';

import '../../app/localization/localization.dart';
import '../../app/theme/darb_colors.dart';
import '../../app/theme/darb_tokens.dart';
import '../../shared/widgets/darb_button.dart';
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
    final top =
        MediaQuery.paddingOf(context).top + _SearchEntry.heightFor(context);
    return Column(
      children: [
        Expanded(
          child: Stack(
            fit: StackFit.expand,
            children: [
              map.build(context, obscured: EdgeInsets.only(top: top)),
              Align(
                alignment: Alignment.topCenter,
                child: ColoredBox(
                  color: context.colors.background,
                  child: SafeArea(bottom: false, child: search),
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
              search,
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

/// The question at the head of the page. Opens the search screen.
class _SearchEntry extends StatelessWidget {
  const _SearchEntry({required this.onTap});

  final VoidCallback onTap;

  /// Set as a headline already, so it grows less than the text around it.
  static TextScaler _scaler(BuildContext context) =>
      MediaQuery.textScalerOf(context).clamp(maxScaleFactor: 1.3);

  /// The map needs this before layout to keep clear of the entry.
  static double heightFor(BuildContext context) {
    final style = Theme.of(context).textTheme.headlineMedium!;
    final line = _scaler(context).scale(style.fontSize!) * style.height!;
    return line + DarbSpace.xl * 2;
  }

  @override
  Widget build(BuildContext context) => Semantics(
    button: true,
    child: SizedBox(
      height: heightFor(context),
      child: Material(
        color: context.colors.background,
        shape: Border(bottom: BorderSide(color: context.colors.line)),
        child: InkWell(
          onTap: onTap,
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: DarbSpace.lg),
            child: Row(
              children: [
                Expanded(
                  child: Text(
                    context.l10n.searchOpen,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    textScaler: _scaler(context),
                    style: Theme.of(context).textTheme.headlineMedium,
                  ),
                ),
                const Icon(Icons.search_sharp, size: 28),
              ],
            ),
          ),
        ),
      ),
    ),
  );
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
        color: context.colors.background,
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
                  Text(l10n.homeNoDestination, style: text.bodyLarge)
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
