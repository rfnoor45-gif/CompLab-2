import 'package:material_ui/material_ui.dart';

import '../../shared/widgets/darb_logo.dart';
import '../localization/localization.dart';
import '../theme/darb_colors.dart';
import '../theme/darb_tokens.dart';

typedef DarbDestination = ({IconData icon, IconData activeIcon, String label});

/// The main navigation. The current section has a filled icon, dark text, and
/// the red block from the end of the road in the logo, which slides along the
/// edge to it.
class DarbNavigation extends StatelessWidget {
  const DarbNavigation({
    required this.axis,
    required this.destinations,
    required this.selected,
    required this.onSelected,
    super.key,
  });

  /// Horizontal is the phone bar, vertical the side rail.
  final Axis axis;
  final List<DarbDestination> destinations;
  final int selected;
  final ValueChanged<int> onSelected;

  static const double _barHeight = 64;
  static const double _railItemHeight = 76;
  static const double _markLength = 22;
  static const double _markThickness = 4;

  @override
  Widget build(BuildContext context) {
    final c = context.colors;
    final isBar = axis == Axis.horizontal;
    final line = BorderSide(color: c.line);
    return Semantics(
      container: true,
      explicitChildNodes: true,
      label: context.l10n.mainNavigation,
      child: Material(
        color: c.surface,
        child: DecoratedBox(
          decoration: BoxDecoration(
            border: isBar
                ? BorderDirectional(top: line)
                : BorderDirectional(end: line),
          ),
          child: SafeArea(
            top: !isBar,
            child: MediaQuery.withClampedTextScaling(
              // Labels have a quarter of the width. Beyond this they would be
              // cut; the icon and the spoken label carry the rest.
              maxScaleFactor: 1.3,
              child: isBar ? _bar(context) : _rail(context),
            ),
          ),
        ),
      ),
    );
  }

  List<Widget> _items() => [
    for (final (index, destination) in destinations.indexed)
      _Item(
        destination: destination,
        selected: index == selected,
        onTap: () => onSelected(index),
      ),
  ];

  Widget _bar(BuildContext context) => Stack(
    children: [
      ConstrainedBox(
        constraints: const BoxConstraints(minHeight: _barHeight),
        child: Row(
          children: [for (final item in _items()) Expanded(child: item)],
        ),
      ),
      _mark(context),
    ],
  );

  Widget _rail(BuildContext context) => SingleChildScrollView(
    child: SizedBox(
      width: DarbSize.railWidth,
      child: Column(
        children: [
          const Padding(
            padding: EdgeInsets.symmetric(vertical: DarbSpace.xl),
            child: DarbLogo.mark(height: 32),
          ),
          Stack(
            children: [
              Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  for (final item in _items())
                    SizedBox(height: _railItemHeight, child: item),
                ],
              ),
              _mark(context),
            ],
          ),
        ],
      ),
    ),
  );

  Widget _mark(BuildContext context) {
    final isBar = axis == Axis.horizontal;
    final count = destinations.length;
    final position = -1 + 2 * selected / (count - 1);
    return Positioned.fill(
      child: IgnorePointer(
        child: AnimatedAlign(
          duration: context.motion(DarbMotion.standard),
          curve: DarbMotion.curve,
          alignment: isBar
              ? AlignmentDirectional(position, -1)
              : AlignmentDirectional(-1, position),
          child: FractionallySizedBox(
            widthFactor: isBar ? 1 / count : null,
            heightFactor: isBar ? null : 1 / count,
            child: Align(
              alignment: isBar
                  ? Alignment.topCenter
                  : AlignmentDirectional.centerStart,
              widthFactor: isBar ? null : 1,
              child: Container(
                width: isBar ? _markLength : _markThickness,
                height: isBar ? _markThickness : _markLength,
                color: context.colors.accent,
              ),
            ),
          ),
        ),
      ),
    );
  }
}

class _Item extends StatelessWidget {
  const _Item({
    required this.destination,
    required this.selected,
    required this.onTap,
  });

  final DarbDestination destination;
  final bool selected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final c = context.colors;
    final colour = selected ? c.ink : c.inkMuted;
    return MergeSemantics(
      child: Semantics(
        button: true,
        selected: selected,
        child: InkWell(
          onTap: onTap,
          child: ConstrainedBox(
            constraints: const BoxConstraints(
              minHeight: DarbNavigation._barHeight,
            ),
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              mainAxisSize: MainAxisSize.min,
              children: [
                AnimatedSwitcher(
                  duration: context.motion(DarbMotion.quick),
                  child: Icon(
                    selected ? destination.activeIcon : destination.icon,
                    key: ValueKey(selected),
                    color: colour,
                  ),
                ),
                const SizedBox(height: DarbSpace.xs),
                Text(
                  destination.label,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: Theme.of(context).textTheme.labelSmall!
                      .copyWith(color: colour),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
