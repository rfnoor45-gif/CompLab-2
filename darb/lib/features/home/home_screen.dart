import 'package:material_ui/material_ui.dart';

import '../../app/localization/localization.dart';
import '../../app/settings/settings_controller.dart';
import '../../app/theme/darb_icons.dart';
import '../../app/theme/darb_tokens.dart';
import '../../domain/recent_places_controller.dart';
import '../../domain/trip_draft_controller.dart';
import '../../shared/widgets/darb_button.dart';
import '../../shared/widgets/darb_logo.dart';
import '../../shared/widgets/darb_surface.dart';
import '../map/map_surface.dart';
import 'home_panel.dart';
import 'map_sheets.dart';

/// Where DARB opens: the map, and over it a sheet with what to do next.
///
/// On phones the sheet rests high while there is no map, so that search comes
/// first. When Phase 02 brings the map, [_HomeScreenState._restingMap] is the
/// one number to change to give the map the screen.
class HomeScreen extends StatefulWidget {
  const HomeScreen({
    required this.map,
    required this.trip,
    required this.recent,
    required this.settings,
    required this.onSearch,
    required this.onOpenTrip,
    required this.onOpenReports,
    super.key,
  });

  final MapSurface map;
  final TripDraftController trip;
  final RecentPlacesController recent;
  final SettingsController settings;
  final ValueChanged<TripStop> onSearch;
  final VoidCallback onOpenTrip;
  final VoidCallback onOpenReports;

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  /// Height of map left free when the sheet rests.
  static const double _restingMap = 224;

  /// Height of the logo's band at the top.
  static const double _logoBand = 60;

  /// Least free height that still has room for the controls below the logo.
  static const double _leastForControls = 64;

  final DraggableScrollableController _sheet = DraggableScrollableController();
  final ValueNotifier<EdgeInsets> _obscured = ValueNotifier(EdgeInsets.zero);
  final ValueNotifier<bool> _isLowered = ValueNotifier(false);

  double _headerHeight = 0;
  double _lowest = 0;
  double _resting = 0;
  EdgeInsets _fixed = EdgeInsets.zero;

  @override
  void initState() {
    super.initState();
    _sheet.addListener(_follow);
  }

  @override
  void dispose() {
    _sheet.dispose();
    _obscured.dispose();
    _isLowered.dispose();
    super.dispose();
  }

  /// Passes the position of the sheet on without rebuilding anything.
  void _follow() {
    if (!mounted || !_sheet.isAttached) return;
    _obscured.value = _fixed.copyWith(bottom: _sheet.pixels);
    _isLowered.value = _sheet.size < (_lowest + _resting) / 2;
  }

  void _toggleSheet() {
    final target = _isLowered.value ? _resting : _lowest;
    final duration = context.motion(DarbMotion.standard);
    if (duration == Duration.zero) {
      _sheet.jumpTo(target);
    } else {
      _sheet.animateTo(target, duration: duration, curve: DarbMotion.curve);
    }
  }

  @override
  Widget build(BuildContext context) => Scaffold(
    // Search covers this screen with its keyboard; nothing here has to move.
    resizeToAvoidBottomInset: false,
    body: LayoutBuilder(
      builder: (context, constraints) =>
          constraints.maxWidth >= DarbBreakpoint.rail - DarbSize.railWidth
          ? _wide(context, constraints.biggest)
          : _narrow(context, constraints.biggest),
    ),
  );

  Widget _narrow(BuildContext context, Size size) {
    final safeTop = MediaQuery.paddingOf(context).top;
    _fixed = EdgeInsets.only(top: safeTop + _logoBand);
    _lowest = ((_headerHeight + DarbSpace.sm) / size.height).clamp(0.1, 0.9);
    final highest = (1 - (safeTop + DarbSpace.sm) / size.height).clamp(
      _lowest,
      1.0,
    );
    _resting = (1 - (safeTop + _restingMap) / size.height).clamp(
      _lowest,
      highest,
    );
    if (!_sheet.isAttached) {
      // Nobody listens before the first frame.
      _obscured.value = _fixed.copyWith(bottom: _resting * size.height);
    } else {
      WidgetsBinding.instance.addPostFrameCallback((_) => _follow());
    }

    return Stack(
      children: [
        Positioned.fill(child: widget.map.build(context, obscured: _obscured)),
        PositionedDirectional(
          start: DarbSpace.lg,
          top: safeTop + DarbSpace.lg,
          child: const DarbLogo.lockup(),
        ),
        ValueListenableBuilder(
          valueListenable: _obscured,
          builder: (context, insets, controls) {
            final hasRoom = size.height - insets.vertical >= _leastForControls;
            return PositionedDirectional(
              end: DarbSpace.lg,
              bottom: insets.bottom + DarbSpace.lg,
              child: IgnorePointer(
                ignoring: !hasRoom,
                child: ExcludeSemantics(
                  excluding: !hasRoom,
                  child: AnimatedOpacity(
                    duration: context.motion(DarbMotion.quick),
                    opacity: hasRoom ? 1 : 0,
                    child: controls,
                  ),
                ),
              ),
            );
          },
          child: ValueListenableBuilder(
            valueListenable: _isLowered,
            builder: (context, isLowered, _) =>
                _controls(context, isLowered: isLowered),
          ),
        ),
        DraggableScrollableSheet(
          controller: _sheet,
          initialChildSize: _resting,
          minChildSize: _lowest,
          maxChildSize: highest,
          snap: true,
          snapSizes: [
            if (_resting > _lowest + 0.01 && _resting < highest - 0.01)
              _resting,
          ],
          snapAnimationDuration: DarbMotion.standard,
          builder: (context, scroll) =>
              HomeSheet(child: _panel(scroll: scroll)),
        ),
      ],
    );
  }

  Widget _wide(BuildContext context, Size size) {
    final safe = MediaQuery.paddingOf(context);
    const side = DarbSize.sidePanelWidth + DarbSpace.lg * 2;
    _obscured.value = EdgeInsetsDirectional.only(
      start: side,
      top: safe.top,
      bottom: safe.bottom,
    ).resolve(Directionality.of(context));
    return Stack(
      children: [
        Positioned.fill(child: widget.map.build(context, obscured: _obscured)),
        PositionedDirectional(
          end: DarbSpace.lg,
          bottom: safe.bottom + DarbSpace.lg,
          child: _controls(context),
        ),
        PositionedDirectional(
          start: DarbSpace.lg,
          top: safe.top + DarbSpace.lg,
          bottom: safe.bottom + DarbSpace.lg,
          width: DarbSize.sidePanelWidth,
          child: Align(
            alignment: Alignment.topCenter,
            child: DarbSurface(
              elevation: DarbElevation.floating,
              radius: DarbRadius.xl,
              child: _panel(),
            ),
          ),
        ),
      ],
    );
  }

  Widget _panel({ScrollController? scroll}) => HomePanel(
    scroll: scroll,
    onHeaderHeight: (height) {
      if (height != _headerHeight) setState(() => _headerHeight = height);
    },
    trip: widget.trip,
    recent: widget.recent,
    onSearch: widget.onSearch,
    onOpenTrip: widget.onOpenTrip,
    onOpenReports: widget.onOpenReports,
  );

  /// [isLowered] is null where there is no sheet to move.
  Widget _controls(BuildContext context, {bool? isLowered}) {
    final l10n = context.l10n;
    return DarbMapControls(
      controls: [
        (
          icon: DarbIcons.stack,
          label: l10n.mapOptions,
          onPressed: () => showMapOptions(context, widget.settings),
        ),
        if (isLowered != null)
          (
            icon: isLowered ? DarbIcons.arrowsIn : DarbIcons.arrowsOut,
            label: isLowered ? l10n.mapCollapse : l10n.mapExpand,
            onPressed: _toggleSheet,
          ),
        (
          // The crossed-out sign: location is off, and the control says why.
          icon: DarbIcons.gpsSlash,
          label: l10n.myLocation,
          onPressed: () => showLocationUnavailable(
            context,
            onPickOrigin: () => widget.onSearch(TripStop.origin),
          ),
        ),
      ],
    );
  }
}
