import 'package:material_ui/material_ui.dart';

import '../../app/theme/darb_colors.dart';
import '../../app/theme/darb_tokens.dart';

/// The DARB card: a flat surface held by a hairline, without a shadow.
class DarbPanel extends StatelessWidget {
  const DarbPanel({required this.child, super.key});

  final Widget child;

  @override
  Widget build(BuildContext context) => Material(
    color: context.colors.surface,
    shape: RoundedRectangleBorder(
      side: BorderSide(color: context.colors.line),
      borderRadius: const BorderRadius.all(Radius.circular(DarbRadius.control)),
    ),
    clipBehavior: Clip.antiAlias,
    child: child,
  );
}

/// Panel rows separated by hairlines.
class DarbRowGroup extends StatelessWidget {
  const DarbRowGroup({required this.children, super.key});

  final List<Widget> children;

  @override
  Widget build(BuildContext context) => DarbPanel(
    child: Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        for (final (index, child) in children.indexed) ...[
          if (index > 0) const Divider(),
          child,
        ],
      ],
    ),
  );
}

/// One line of a list or a settings group. Without [onTap] it is plain
/// information and looks and reads that way.
class DarbRow extends StatelessWidget {
  const DarbRow({
    required this.title,
    this.subtitle,
    this.icon,
    this.trailing,
    this.onTap,
    this.opensPage = false,
    super.key,
  });

  final String title;
  final String? subtitle;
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
          Icon(icon, color: context.colors.inkMuted),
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
          ?trailing,
        ],
      ),
    );
  }
}
