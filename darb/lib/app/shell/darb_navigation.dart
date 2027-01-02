import 'package:material_ui/material_ui.dart';

import '../localization/localization.dart';
import '../theme/darb_colors.dart';
import '../theme/darb_tokens.dart';

typedef DarbDestination = ({IconData icon, String label});

/// The main navigation. A red segment travels along a hairline, like a position
/// on a route, and stops at the current section.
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

  static const double _railWidth = 96;
  static const double _itemHeight = 72;

  @override
  Widget build(BuildContext context) {
    final c = context.colors;
    final isBar = axis == Axis.horizontal;
    final count = destinations.length;
    final position = -1 + 2 * selected / (count - 1);
    final items = [
      for (final (index, destination) in destinations.indexed)
        DecoratedBox(
          position: DecorationPosition.foreground,
          decoration: BoxDecoration(
            border: index == 0
                ? null
                : isBar
                ? BorderDirectional(start: BorderSide(color: c.line))
                : BorderDirectional(top: BorderSide(color: c.line)),
          ),
          child: _Item(
            destination: destination,
            selected: index == selected,
            onTap: () => onSelected(index),
          ),
        ),
    ];

    final line = AnimatedAlign(
      duration: context.motion(DarbMotion.standard),
      curve: DarbMotion.curve,
      alignment: isBar
          ? AlignmentDirectional(position, -1)
          : AlignmentDirectional(1, position),
      child: FractionallySizedBox(
        widthFactor: isBar ? 1 / count : null,
        heightFactor: isBar ? null : 1 / count,
        child: SizedBox(
          width: isBar ? null : DarbSize.route,
          height: isBar ? DarbSize.route : null,
          child: ColoredBox(color: c.accent),
        ),
      ),
    );

    final border = BorderSide(color: c.line);
    return Semantics(
      container: true,
      explicitChildNodes: true,
      label: context.l10n.mainNavigation,
      child: Material(
        color: c.background,
        child: DecoratedBox(
          decoration: BoxDecoration(
            border: isBar
                ? BorderDirectional(top: border)
                : BorderDirectional(end: border),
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
                        Row(
                          children: [for (final i in items) Expanded(child: i)],
                        ),
                        Positioned.fill(child: IgnorePointer(child: line)),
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
                                  SizedBox(height: _itemHeight, child: item),
                              ],
                            ),
                            Positioned.fill(child: IgnorePointer(child: line)),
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
            constraints: const BoxConstraints(minHeight: 68),
            child: Padding(
              // In the first column this is the page margin.
              padding: const EdgeInsetsDirectional.only(start: DarbSpace.lg),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                mainAxisAlignment: MainAxisAlignment.center,
                mainAxisSize: MainAxisSize.min,
                children: [
                  Icon(destination.icon, color: colour),
                  Text(
                    destination.label,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: Theme.of(context).textTheme.labelMedium!.copyWith(
                      color: colour,
                      fontWeight: selected ? FontWeight.w700 : FontWeight.w400,
                    ),
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}
