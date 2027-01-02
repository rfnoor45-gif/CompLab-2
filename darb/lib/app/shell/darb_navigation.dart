import 'package:material_ui/material_ui.dart';

import '../localization/localization.dart';
import '../theme/darb_colors.dart';
import '../theme/darb_tokens.dart';

typedef DarbDestination = ({IconData icon, IconData activeIcon, String label});

/// The main navigation. The current section has a filled icon, dark text and a
/// short red mark that slides along the edge to it.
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

  static const double _barHeight = 68;
  static const double _railWidth = 88;
  static const double _railItemHeight = 76;
  static const double _markLength = 28;
  static const double _markThickness = 3;

  @override
  Widget build(BuildContext context) {
    final c = context.colors;
    final isBar = axis == Axis.horizontal;
    final count = destinations.length;
    final position = -1 + 2 * selected / (count - 1);
    final items = [
      for (final (index, destination) in destinations.indexed)
        _Item(
          destination: destination,
          selected: index == selected,
          onTap: () => onSelected(index),
        ),
    ];

    final mark = AnimatedAlign(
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
            decoration: BoxDecoration(
              color: c.accent,
              borderRadius: isBar
                  ? const BorderRadius.vertical(bottom: Radius.circular(3))
                  : const BorderRadiusDirectional.horizontal(
                      end: Radius.circular(3),
                    ),
            ),
          ),
        ),
      ),
    );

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
              child: isBar
                  ? Stack(
                      children: [
                        ConstrainedBox(
                          constraints: const BoxConstraints(
                            minHeight: _barHeight,
                          ),
                          child: Row(
                            children: [
                              for (final item in items) Expanded(child: item),
                            ],
                          ),
                        ),
                        Positioned.fill(child: IgnorePointer(child: mark)),
                      ],
                    )
                  : SingleChildScrollView(
                      child: SizedBox(
                        width: _railWidth,
                        child: Stack(
                          children: [
                            Column(
                              crossAxisAlignment: CrossAxisAlignment.stretch,
                              children: [
                                for (final item in items)
                                  SizedBox(
                                    height: _railItemHeight,
                                    child: item,
                                  ),
                              ],
                            ),
                            Positioned.fill(child: IgnorePointer(child: mark)),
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
