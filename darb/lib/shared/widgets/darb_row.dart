import 'package:material_ui/material_ui.dart';

import '../../app/theme/darb_colors.dart';
import '../../app/theme/darb_icons.dart';
import '../../app/theme/darb_tokens.dart';
import 'darb_name.dart';
import 'darb_surface.dart';

/// Rows under each other, separated by hairlines that begin where the text
/// begins.
class DarbRows extends StatelessWidget {
  const DarbRows({required this.children, this.indent = 0, super.key});

  final List<Widget> children;

  /// Extra start of the hairlines, for rows with something before their text.
  final double indent;

  /// [indent] for rows that have an icon.
  static const double iconIndent = DarbSize.icon + DarbSpace.lg;

  /// [indent] for rows that have a [DarbIconTile].
  static const double tileIndent = DarbSize.iconTile + DarbSpace.lg;

  @override
  Widget build(BuildContext context) => Column(
    crossAxisAlignment: CrossAxisAlignment.stretch,
    children: [
      for (final (index, child) in children.indexed) ...[
        if (index > 0)
          Padding(
            padding: EdgeInsetsDirectional.only(
              start: DarbSpace.lg + indent,
              end: DarbSpace.lg,
            ),
            child: const Divider(),
          ),
        child,
      ],
    ],
  );
}

/// [DarbRows] on a surface of their own, for pages.
class DarbGroup extends StatelessWidget {
  const DarbGroup({required this.children, this.indent = 0, super.key});

  final List<Widget> children;

  /// See [DarbRows.indent].
  final double indent;

  @override
  Widget build(BuildContext context) => DarbSurface(
    child: DarbRows(indent: indent, children: children),
  );
}

/// One line of information or one thing to open. Without [onTap] it is plain
/// information and looks and reads that way.
class DarbRow extends StatelessWidget {
  const DarbRow({
    required this.title,
    this.titleIsName = false,
    this.subtitle,
    this.value,
    this.icon,
    this.leading,
    this.trailing,
    this.action,
    this.onTap,
    this.opensMore = false,
    super.key,
  });

  final String title;

  /// Set when [title] was typed by a person. See [DarbName].
  final bool titleIsName;
  final String? subtitle;

  /// A short fact at the end of the row, or below the title when text is large.
  final String? value;
  final IconData? icon;

  /// Instead of [icon], for example a [DarbIconTile].
  final Widget? leading;

  /// A separate control beside the row, outside its tap area.
  final Widget? trailing;

  /// What a tap does, in a word, when the title doesn't say it.
  final String? action;
  final VoidCallback? onTap;

  /// Adds a caret, for rows that open a page or a sheet.
  final bool opensMore;

  @override
  Widget build(BuildContext context) {
    final c = context.colors;
    final text = Theme.of(context).textTheme;
    final stacked = context.stacksForText;
    final content = Row(
      children: [
        if (leading != null || icon != null) ...[
          leading ?? Icon(icon, color: c.ink),
          const SizedBox(width: DarbSpace.lg),
        ],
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
              if (action != null && stacked)
                Text(action!, style: text.titleSmall),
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
        if (action != null && !stacked) ...[
          const SizedBox(width: DarbSpace.lg),
          Text(action!, style: text.titleSmall),
        ],
        if (opensMore) ...[
          const SizedBox(width: DarbSpace.sm),
          Icon(
            DarbIcons.caretRight,
            size: DarbSize.iconSmall,
            color: c.inkMuted,
          ),
        ],
      ],
    );

    return ConstrainedBox(
      constraints: const BoxConstraints(minHeight: DarbSize.touch),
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
    required this.icon,
    required this.value,
    required this.onChanged,
    this.subtitle,
    super.key,
  });

  final String title;
  final IconData icon;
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
              Icon(icon),
              const SizedBox(width: DarbSpace.lg),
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

/// Stands where content will be once there is some. Looks like the rows it
/// stands for, in muted ink.
class DarbEmptyState extends StatelessWidget {
  const DarbEmptyState({
    required this.icon,
    required this.title,
    required this.body,
    super.key,
  });

  final IconData icon;
  final String title;
  final String body;

  @override
  Widget build(BuildContext context) => DarbRow(
    leading: Icon(icon, color: context.colors.inkMuted),
    title: title,
    subtitle: body,
  );
}

/// Says plainly what isn't available yet and when it arrives.
class DarbNotice extends StatelessWidget {
  const DarbNotice({required this.body, this.title, super.key});

  final String? title;
  final String body;

  @override
  Widget build(BuildContext context) {
    final text = Theme.of(context).textTheme;
    final stacked = context.stacksForText;
    final words = MergeSemantics(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          if (title != null) Text(title!, style: text.titleSmall),
          Text(body, style: text.bodyMedium),
        ],
      ),
    );
    return DecoratedBox(
      decoration: BoxDecoration(
        color: context.colors.field,
        borderRadius: const BorderRadius.all(Radius.circular(DarbRadius.md)),
      ),
      child: Padding(
        padding: const EdgeInsets.all(DarbSpace.lg),
        child: Flex(
          direction: stacked ? Axis.vertical : Axis.horizontal,
          mainAxisSize: stacked ? MainAxisSize.min : MainAxisSize.max,
          crossAxisAlignment: CrossAxisAlignment.start,
          spacing: stacked ? DarbSpace.sm : DarbSpace.lg,
          children: [
            const ExcludeSemantics(child: Icon(DarbIcons.clock)),
            if (stacked) words else Expanded(child: words),
          ],
        ),
      ),
    );
  }
}
