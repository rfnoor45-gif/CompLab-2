import 'package:material_ui/material_ui.dart';

import '../../app/localization/localization.dart';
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
              DarbSpace.md,
              DarbSpace.lg,
              DarbSpace.xxl,
            ),
            children: [
              if (onBack != null)
                Align(
                  alignment: AlignmentDirectional.centerStart,
                  child: DarbIconButton(
                    icon: Icons.arrow_back_rounded,
                    label: context.l10n.back,
                    onPressed: onBack,
                    filled: true,
                  ),
                ),
              ConstrainedBox(
                constraints: const BoxConstraints(minHeight: 56),
                child: Row(
                  children: [
                    Expanded(
                      child: Semantics(
                        header: true,
                        child: Text(
                          title,
                          style: Theme.of(context).textTheme.displaySmall,
                        ),
                      ),
                    ),
                    ?action,
                  ],
                ),
              ),
              const SizedBox(height: DarbSpace.md),
              ...children,
            ],
          ),
        ),
      ),
    ),
  );
}

/// A titled part of a [DarbPage].
class DarbSection extends StatelessWidget {
  const DarbSection({required this.title, required this.child, super.key});

  final String title;
  final Widget child;

  @override
  Widget build(BuildContext context) => Padding(
    padding: const EdgeInsets.only(top: DarbSpace.xl),
    child: Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Semantics(
          header: true,
          child: Text(title, style: Theme.of(context).textTheme.titleLarge),
        ),
        const SizedBox(height: DarbSpace.md),
        child,
      ],
    ),
  );
}
