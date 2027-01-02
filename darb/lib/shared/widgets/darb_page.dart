import 'package:material_ui/material_ui.dart';

import '../../app/localization/localization.dart';
import '../../app/theme/darb_tokens.dart';
import 'darb_button.dart';

/// A scrolling page under one large title. The column is capped at a readable
/// width and stays on the starting side of wide windows.
class DarbPage extends StatelessWidget {
  const DarbPage({
    required this.title,
    required this.children,
    this.onBack,
    super.key,
  });

  final String title;

  /// Shows a back button when set.
  final VoidCallback? onBack;
  final List<Widget> children;

  @override
  Widget build(BuildContext context) => Scaffold(
    body: SafeArea(
      bottom: false,
      child: Align(
        alignment: AlignmentDirectional.topStart,
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: DarbSize.pageWidth),
          child: ListView(
            padding: const EdgeInsets.fromLTRB(
              DarbSpace.lg,
              DarbSpace.xl,
              DarbSpace.lg,
              DarbSpace.xxxl,
            ),
            children: [
              if (onBack != null)
                Align(
                  alignment: AlignmentDirectional.centerStart,
                  child: DarbIconButton(
                    icon: Icons.arrow_back_sharp,
                    label: context.l10n.back,
                    onPressed: onBack,
                  ),
                ),
              Semantics(
                header: true,
                child: Text(
                  title,
                  style: Theme.of(context).textTheme.displaySmall,
                ),
              ),
              const SizedBox(height: DarbSpace.xl),
              ...children,
            ],
          ),
        ),
      ),
    ),
  );
}

/// A titled group within a [DarbPage].
class DarbSection extends StatelessWidget {
  const DarbSection({required this.title, required this.child, super.key});

  final String title;
  final Widget child;

  @override
  Widget build(BuildContext context) => Padding(
    padding: const EdgeInsets.only(bottom: DarbSpace.xxl),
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
