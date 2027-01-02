import 'package:material_ui/material_ui.dart';

import '../../app/theme/darb_colors.dart';
import '../../app/theme/darb_tokens.dart';

/// Picks one of two to four short options that are all visible. The chosen one
/// is a raised segment that slides to the next choice.
///
/// With very large text the options stack, so that no word is cut.
class DarbChoice<T> extends StatelessWidget {
  const DarbChoice({
    required this.label,
    required this.options,
    required this.value,
    required this.onChanged,
    super.key,
  });

  /// Spoken name of the whole group.
  final String label;
  final Map<T, String> options;
  final T value;
  final ValueChanged<T> onChanged;

  @override
  Widget build(BuildContext context) {
    final c = context.colors;
    final count = options.length;
    final selected = options.keys.toList().indexOf(value);
    final position = count < 2 ? 0.0 : -1 + 2 * selected / (count - 1);
    final stacked = context.stacksForText;
    const radius = BorderRadius.all(Radius.circular(DarbRadius.sm));

    final children = [
      for (final MapEntry(:key, value: text) in options.entries)
        Expanded(
          child: _Option(
            text: text,
            selected: key == value,
            onTap: () => onChanged(key),
          ),
        ),
    ];

    return Semantics(
      container: true,
      explicitChildNodes: true,
      label: label,
      child: Material(
        color: c.field,
        borderRadius: const BorderRadius.all(Radius.circular(DarbRadius.md)),
        child: Padding(
          padding: const EdgeInsets.all(DarbSpace.xs),
          child: Stack(
            children: [
              if (selected >= 0)
                Positioned.fill(
                  child: AnimatedAlign(
                    duration: context.motion(DarbMotion.standard),
                    curve: DarbMotion.curve,
                    alignment: stacked
                        ? AlignmentDirectional(0, position)
                        : AlignmentDirectional(position, 0),
                    child: FractionallySizedBox(
                      widthFactor: stacked ? 1 : 1 / count,
                      heightFactor: stacked ? 1 / count : 1,
                      child: DecoratedBox(
                        decoration: BoxDecoration(
                          color: c.control,
                          borderRadius: radius,
                          boxShadow: [
                            BoxShadow(
                              color: c.shadow.withValues(alpha: 0.12),
                              blurRadius: 4,
                              offset: const Offset(0, 1),
                            ),
                          ],
                        ),
                      ),
                    ),
                  ),
                ),
              IntrinsicHeight(
                child: stacked
                    ? Column(children: children)
                    : Row(
                        crossAxisAlignment: CrossAxisAlignment.stretch,
                        children: children,
                      ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _Option extends StatelessWidget {
  const _Option({
    required this.text,
    required this.selected,
    required this.onTap,
  });

  final String text;
  final bool selected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final c = context.colors;
    return Semantics(
      button: true,
      inMutuallyExclusiveGroup: true,
      checked: selected,
      child: InkWell(
        onTap: onTap,
        borderRadius: const BorderRadius.all(Radius.circular(DarbRadius.sm)),
        child: Container(
          constraints: const BoxConstraints(minHeight: DarbSize.touchCompact),
          alignment: Alignment.center,
          padding: const EdgeInsets.symmetric(
            horizontal: DarbSpace.sm,
            vertical: DarbSpace.xs,
          ),
          child: AnimatedDefaultTextStyle(
            duration: context.motion(DarbMotion.quick),
            textAlign: TextAlign.center,
            style: Theme.of(context).textTheme.titleSmall!
                .copyWith(color: selected ? c.ink : c.inkMuted),
            child: Text(text),
          ),
        ),
      ),
    );
  }
}
