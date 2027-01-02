import 'package:material_ui/material_ui.dart';

import '../../app/localization/localization.dart';
import '../../app/theme/darb_icons.dart';
import '../../app/theme/darb_tokens.dart';
import 'darb_button.dart';

/// A scrolling page under one title, capped at a readable width.
class DarbPage extends StatelessWidget {
  const DarbPage({
    required this.title,
    required this.children,
    this.onBack,
    this.action,
    super.key,
  });

  final String title;

  /// Shows a back button when set.
  final VoidCallback? onBack;

  /// One small action that concerns the whole page, beside the title.
  final Widget? action;
  final List<Widget> children;

  @override
  Widget build(BuildContext context) => Scaffold(
    body: SafeArea(
      bottom: false,
      child: Align(
        alignment: Alignment.topCenter,
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: DarbSize.pageWidth),
          child: ListView(
            padding: const EdgeInsets.fromLTRB(
              DarbSpace.lg,
              DarbSpace.lg,
              DarbSpace.lg,
              DarbSpace.xxl,
            ),
            children: [
              if (onBack != null)
                Align(
                  alignment: AlignmentDirectional.centerStart,
                  child: DarbIconButton(
                    icon: DarbIcons.arrowLeft,
                    label: context.l10n.back,
                    onPressed: onBack,
                    outlined: true,
                  ),
                ),
              _header(context),
              const SizedBox(height: DarbSpace.lg),
              ...children,
            ],
          ),
        ),
      ),
    ),
  );

  /// Title and action on one line, or below each other when text is large.
  Widget _header(BuildContext context) {
    final heading = Semantics(
      header: true,
      child: Text(title, style: Theme.of(context).textTheme.displaySmall),
    );
    if (context.stacksForText) {
      return Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [heading, ?action],
      );
    }
    return ConstrainedBox(
      constraints: const BoxConstraints(minHeight: DarbSize.touch),
      child: Row(
        children: [
          Expanded(child: heading),
          ?action,
        ],
      ),
    );
  }
}

/// The quiet heading above a part of a page or sheet.
class DarbHeading extends StatelessWidget {
  const DarbHeading(this.title, {super.key});

  final String title;

  @override
  Widget build(BuildContext context) => Semantics(
    header: true,
    child: Text(title, style: Theme.of(context).textTheme.labelMedium),
  );
}

/// A titled part of a [DarbPage].
class DarbSection extends StatelessWidget {
  const DarbSection({
    required this.title,
    required this.child,
    this.hint,
    super.key,
  });

  final String title;

  /// One sentence on what to do here, when the content doesn't show it.
  final String? hint;
  final Widget child;

  @override
  Widget build(BuildContext context) => Padding(
    padding: const EdgeInsets.only(top: DarbSpace.xxl),
    child: Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        DarbHeading(title),
        if (hint != null)
          Text(hint!, style: Theme.of(context).textTheme.bodySmall),
        const SizedBox(height: DarbSpace.md),
        child,
      ],
    ),
  );
}
