import 'package:material_ui/material_ui.dart';

import '../../app/theme/darb_colors.dart';
import '../../app/theme/darb_tokens.dart';

/// Picks one of two to four short options that are all visible.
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
    return Semantics(
      container: true,
      explicitChildNodes: true,
      label: label,
      child: Material(
        color: c.surface,
        shape: RoundedRectangleBorder(
          side: BorderSide(color: c.outline),
          borderRadius: const BorderRadius.all(
            Radius.circular(DarbRadius.control),
          ),
        ),
        clipBehavior: Clip.antiAlias,
        child: IntrinsicHeight(
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              for (final MapEntry(:key, value: text) in options.entries)
                Expanded(
                  child: _Option(
                    text: text,
                    selected: key == value,
                    onTap: () => onChanged(key),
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
      child: Ink(
        color: selected ? c.ink : c.surface,
        child: InkWell(
          onTap: onTap,
          child: Container(
            constraints: const BoxConstraints(minHeight: DarbSize.touch),
            alignment: Alignment.center,
            padding: const EdgeInsets.all(DarbSpace.sm),
            child: Text(
              text,
              textAlign: TextAlign.center,
              style: Theme.of(context).textTheme.titleSmall!
                  .copyWith(color: selected ? c.background : c.ink),
            ),
          ),
        ),
      ),
    );
  }
}
