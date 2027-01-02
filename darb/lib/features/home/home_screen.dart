import 'dart:math' as math;

import 'package:material_ui/material_ui.dart';

import '../../app/localization/localization.dart';
import '../../app/settings/settings_controller.dart';
import '../../app/theme/darb_colors.dart';
import '../../app/theme/darb_tokens.dart';
import '../../shared/widgets/darb_button.dart';
import '../../shared/widgets/darb_mark.dart';
import '../../shared/widgets/darb_surface.dart';
import '../../shared/widgets/measured_height.dart';
import '../map/map_surface.dart';
import '../navigation/trip_draft_controller.dart';
import '../search/recent_searches_controller.dart';
import 'map_sheets.dart';
import 'trip_panel.dart';

/// The map workspace. The map fills the screen; search, controls and the trip
/// panel float over it and can be moved out of the way.
class HomeScreen extends StatefulWidget {
  const HomeScreen({
    required this.map,
    required this.trip,
    required this.recent,
    required this.settings,
    required this.onSearch,
    required this.onPickOrigin,
    required this.onOpenTrip,
    super.key,
  });

  final MapSurface map;
  final TripDraftController trip;
  final RecentSearchesController recent;
  final SettingsController settings;
  final VoidCallback onSearch;
  final VoidCallback onPickOrigin;
  final VoidCallback onOpenTrip;

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  static const double _margin = DarbSpace.lg;

  /// Least height left for the map when the panel holds a lot of text.
  static const double _minMapHeight = 120;

  double _searchHeight = 0;
  double _panelHeight = 0;
  bool _expanded = false;

  @override
  Widget build(BuildContext context) => Scaffold(
    // Search covers this screen with its keyboard; nothing here has to move.
    resizeToAvoidBottomInset: false,
    body: LayoutBuilder(
      builder: (context, constraints) =>
          constraints.maxWidth >= DarbBreakpoint.rail - 88
          ? _wide(context, constraints.biggest)
          : _narrow(context, constraints.biggest),
    ),
  );

  Widget _narrow(BuildContext context, Size size) {
    final safeTop = MediaQuery.paddingOf(context).top;
    final top = safeTop + DarbSpace.sm + _searchHeight;
    final bottom = _expanded ? 0.0 : _panelHeight;
    final free = size.height - (_expanded ? safeTop : top) - bottom;
    return Stack(
      children: [
        Positioned.fill(
          child: widget.map.build(
            context,
            obscured: EdgeInsets.only(
              top: _expanded ? safeTop : top,
              bottom: bottom,
            ),
          ),
        ),
        Positioned(
          top: safeTop + DarbSpace.sm,
          left: _margin,
          right: _margin,
          child: _Retreating(
            away: _expanded,
            towards: const Offset(0, -1.6),
            child: MeasuredHeight(
              onChanged: (height) => setState(() => _searchHeight = height),
              child: _SearchBar(onTap: widget.onSearch),
            ),
          ),
        ),
        AnimatedPositionedDirectional(
          duration: context.motion(DarbMotion.standard),
          curve: DarbMotion.curve,
          end: _margin,
          bottom: bottom + _margin,
          child: _controls(context, free),
        ),
        Positioned(
          left: 0,
          right: 0,
          bottom: 0,
          child: _Retreating(
            away: _expanded,
            towards: const Offset(0, 1),
            child: MeasuredHeight(
              onChanged: (height) => setState(() => _panelHeight = height),
              child: ConstrainedBox(
                constraints: BoxConstraints(
                  maxHeight: math.max(size.height - top - _minMapHeight, 120),
                ),
                child: _PanelSheet(child: _panel()),
              ),
            ),
          ),
        ),
      ],
    );
  }

  Widget _wide(BuildContext context, Size size) {
    final safe = MediaQuery.paddingOf(context);
    final side = _expanded ? 0.0 : DarbSize.sidePanelWidth + _margin;
    final isRtl = Directionality.of(context) == TextDirection.rtl;
    return Stack(
      children: [
        Positioned.fill(
          child: widget.map.build(
            context,
            obscured: EdgeInsets.only(
              top: safe.top,
              bottom: safe.bottom,
              left: isRtl ? 0 : side,
              right: isRtl ? side : 0,
            ),
          ),
        ),
        PositionedDirectional(
          start: _margin,
          top: safe.top + _margin,
          bottom: safe.bottom + _margin,
          width: DarbSize.sidePanelWidth,
          child: _Retreating(
            away: _expanded,
            towards: Offset(isRtl ? 1.1 : -1.1, 0),
            child: Column(
              children: [
                _SearchBar(onTap: widget.onSearch),
                const SizedBox(height: DarbSpace.md),
                Flexible(
                  child: DarbSurface(
                    elevation: DarbElevation.floating,
                    child: SingleChildScrollView(child: _panel()),
                  ),
                ),
              ],
            ),
          ),
        ),
        PositionedDirectional(
          end: _margin,
          bottom: safe.bottom + _margin,
          child: _controls(context, size.height),
        ),
      ],
    );
  }

  Widget _panel() => TripPanel(
    trip: widget.trip,
    recent: widget.recent,
    onSearch: widget.onSearch,
    onOpenTrip: widget.onOpenTrip,
  );

  /// Side by side when the strip of free map is too low for a column.
  Widget _controls(BuildContext context, double freeHeight) {
    final l10n = context.l10n;
    final isLow = freeHeight < 220;
    return Flex(
      direction: isLow ? Axis.horizontal : Axis.vertical,
      mainAxisSize: MainAxisSize.min,
      spacing: DarbSpace.sm,
      children: [
        DarbMapControls(
          axis: isLow ? Axis.horizontal : Axis.vertical,
          controls: [
            (
              icon: Icons.layers_outlined,
              label: l10n.mapOptions,
              onPressed: () => showMapOptions(context, widget.settings),
            ),
            (
              icon: _expanded
                  ? Icons.close_fullscreen_rounded
                  : Icons.open_in_full_rounded,
              label: _expanded ? l10n.mapCollapse : l10n.mapExpand,
              onPressed: () => setState(() => _expanded = !_expanded),
            ),
          ],
        ),
        DarbMapControls(
          controls: [
            (
              // The crossed-out sign: location is off, and the control says why.
              icon: Icons.location_disabled_rounded,
              label: l10n.myLocation,
              onPressed: () => showLocationUnavailable(
                context,
                onPickOrigin: widget.onPickOrigin,
              ),
            ),
          ],
        ),
      ],
    );
  }
}

/// Slides its child off and makes it unreachable while it is away.
class _Retreating extends StatelessWidget {
  const _Retreating({
    required this.away,
    required this.towards,
    required this.child,
  });

  final bool away;
  final Offset towards;
  final Widget child;

  @override
  Widget build(BuildContext context) => ExcludeFocus(
    excluding: away,
    child: ExcludeSemantics(
      excluding: away,
      child: IgnorePointer(
        ignoring: away,
        child: AnimatedSlide(
          duration: context.motion(DarbMotion.standard),
          curve: DarbMotion.curve,
          offset: away ? towards : Offset.zero,
          child: child,
        ),
      ),
    ),
  );
}

/// The panel docked to the bottom of phones, in one piece with the navigation.
class _PanelSheet extends StatelessWidget {
  const _PanelSheet({required this.child});

  final Widget child;

  @override
  Widget build(BuildContext context) {
    const shape = BorderRadius.vertical(top: Radius.circular(DarbRadius.xl));
    return DecoratedBox(
      decoration: BoxDecoration(
        borderRadius: shape,
        boxShadow: DarbElevation.overlay.shadows(context.colors.shadow),
      ),
      child: Material(
        color: context.colors.surface,
        borderRadius: shape,
        clipBehavior: Clip.antiAlias,
        child: SingleChildScrollView(child: child),
      ),
    );
  }
}

/// Looks like a search field and opens the search screen.
class _SearchBar extends StatelessWidget {
  const _SearchBar({required this.onTap});

  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) => DarbPressable(
    child: DarbSurface(
      elevation: DarbElevation.floating,
      child: MergeSemantics(
        child: Semantics(
          button: true,
          child: InkWell(
            onTap: onTap,
            child: ConstrainedBox(
              constraints: const BoxConstraints(minHeight: 56),
              child: Padding(
                padding: const EdgeInsets.symmetric(
                  horizontal: DarbSpace.lg,
                  vertical: DarbSpace.sm,
                ),
                child: Row(
                  children: [
                    const ExcludeSemantics(child: DarbMark(size: 28)),
                    const SizedBox(width: DarbSpace.md),
                    Expanded(
                      child: Text(
                        context.l10n.searchOpen,
                        style: Theme.of(context).textTheme.titleMedium,
                      ),
                    ),
                    Icon(Icons.search_rounded, color: context.colors.inkMuted),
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
