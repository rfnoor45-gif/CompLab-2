import 'package:material_ui/material_ui.dart';

import '../../app/theme/darb_colors.dart';
import '../../app/theme/darb_tokens.dart';

/// Rows separated by hairlines. There is no box around them: the rule of the
/// section above holds them together.
class DarbRowGroup extends StatelessWidget {
  const DarbRowGroup({required this.children, super.key});

  final List<Widget> children;

  @override
  Widget build(BuildContext context) => Column(
    crossAxisAlignment: CrossAxisAlignment.stretch,
    children: [
      for (final (index, child) in children.indexed) ...[
        if (index > 0) const Divider(),
        child,
      ],
    ],
  );
}

/// One line of a list or a settings group, flush with the page margin. Without
/// [onTap] it is plain information and looks and reads that way.
class DarbRow extends StatelessWidget {
  const DarbRow({
    required this.title,
    this.subtitle,
    this.value,
    this.icon,
    this.trailing,
    this.onTap,
    this.opensPage = false,
    super.key,
  });

  final String title;
  final String? subtitle;

  /// A short fact in a second column, as in a table.
  final String? value;
  final IconData? icon;

  /// A separate control beside the row, outside its tap area.
  final Widget? trailing;
  final VoidCallback? onTap;

  /// Adds a chevron, for rows that lead to another page.
  final bool opensPage;

  @override
  Widget build(BuildContext context) {
    final text = Theme.of(context).textTheme;
    final content = Row(
      children: [
        if (icon != null) ...[
          Icon(icon, color: context.colors.ink),
          const SizedBox(width: DarbSpace.lg),
        ],
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(title, style: text.titleSmall),
              if (subtitle != null) Text(subtitle!, style: text.bodySmall),
            ],
          ),
        ),
        if (value != null) ...[
          const SizedBox(width: DarbSpace.lg),
          Expanded(child: Text(value!, style: text.bodyMedium)),
        ],
        if (opensPage) const Icon(Icons.chevron_right_sharp),
      ],
    );

    return ConstrainedBox(
      constraints: const BoxConstraints(minHeight: DarbSize.touch + 4),
      child: Row(
        children: [
          Expanded(
            child: MergeSemantics(
              child: Semantics(
                button: onTap != null,
                child: InkWell(
                  onTap: onTap,
                  child: Padding(
                    padding: const EdgeInsets.symmetric(vertical: DarbSpace.lg),
                    child: content,
                  ),
                ),
              ),
            ),
          ),
          ?trailing,
        ],
      ),
    );
  }
}
