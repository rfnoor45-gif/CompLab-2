import 'package:material_ui/material_ui.dart';

import '../../app/theme/darb_colors.dart';
import '../../app/theme/darb_tokens.dart';
import 'darb_name.dart';
import 'darb_surface.dart';

/// A card of rows, separated where their text begins.
class DarbGroup extends StatelessWidget {
  const DarbGroup({required this.children, super.key});

  final List<Widget> children;

  @override
  Widget build(BuildContext context) => DarbSurface(
    child: Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        for (final (index, child) in children.indexed) ...[
          if (index > 0)
            const Padding(
              padding: EdgeInsetsDirectional.only(start: DarbSpace.lg),
              child: Divider(),
            ),
          child,
        ],
      ],
    ),
  );
}

/// One line of a [DarbGroup]. Without [onTap] it is plain information.
class DarbRow extends StatelessWidget {
  const DarbRow({
    required this.title,
    this.titleIsName = false,
    this.subtitle,
    this.value,
    this.leading,
    this.trailing,
    this.onTap,
    this.opensPage = false,
    super.key,
  });

  final String title;

  /// Set when [title] was typed by a person. See [DarbName].
  final bool titleIsName;
  final String? subtitle;

  /// A short fact at the end of the row, or below the title when text is large.
  final String? value;
  final Widget? leading;

  /// A separate control beside the row, outside its tap area.
  final Widget? trailing;
  final VoidCallback? onTap;

  /// Adds a chevron, for rows that lead to another page.
  final bool opensPage;

  @override
  Widget build(BuildContext context) {
    final text = Theme.of(context).textTheme;
    final muted = context.colors.inkMuted;
    final stacked = context.stacksForText;
    final content = Row(
      children: [
        if (leading != null) ...[leading!, const SizedBox(width: DarbSpace.md)],
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              if (titleIsName)
                DarbName(title, style: text.titleSmall)
              else
                Text(title, style: text.titleSmall),
              if (subtitle != null) Text(subtitle!, style: text.bodySmall),
              if (value != null && stacked)
                Text(value!, style: text.bodyMedium),
            ],
          ),
        ),
        if (value != null && !stacked) ...[
          const SizedBox(width: DarbSpace.lg),
          Expanded(
            child: Text(
              value!,
              textAlign: TextAlign.end,
              style: text.bodyMedium,
            ),
          ),
        ],
        if (opensPage) Icon(Icons.chevron_right_rounded, color: muted),
      ],
    );

    return ConstrainedBox(
      constraints: const BoxConstraints(minHeight: 56),
      child: Row(
        children: [
          Expanded(
            child: MergeSemantics(
              child: Semantics(
                button: onTap != null,
                child: InkWell(
                  onTap: onTap,
                  child: Padding(
                    padding: const EdgeInsets.symmetric(
                      horizontal: DarbSpace.lg,
                      vertical: DarbSpace.md,
                    ),
                    child: content,
                  ),
                ),
              ),
            ),
          ),
          if (trailing != null) ...[
            trailing!,
            const SizedBox(width: DarbSpace.xs),
          ],
        ],
      ),
    );
  }
}

/// A setting that is on or off. The whole row switches it.
class DarbSwitchRow extends StatelessWidget {
  const DarbSwitchRow({
    required this.title,
    required this.value,
    required this.onChanged,
    this.subtitle,
    super.key,
  });

  final String title;
  final String? subtitle;
  final bool value;
  final ValueChanged<bool> onChanged;

  @override
  Widget build(BuildContext context) {
    final text = Theme.of(context).textTheme;
    return MergeSemantics(
      child: InkWell(
        onTap: () => onChanged(!value),
        child: Padding(
          padding: const EdgeInsetsDirectional.fromSTEB(
            DarbSpace.lg,
            DarbSpace.sm,
            DarbSpace.md,
            DarbSpace.sm,
          ),
          child: Row(
            children: [
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(title, style: text.titleSmall),
                    if (subtitle != null)
                      Text(subtitle!, style: text.bodySmall),
                  ],
                ),
              ),
              const SizedBox(width: DarbSpace.md),
              Switch(value: value, onChanged: onChanged),
            ],
          ),
        ),
      ),
    );
  }
}
