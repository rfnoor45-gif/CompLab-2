import 'package:material_ui/material_ui.dart';

import '../../app/localization/localization.dart';
import '../../app/theme/darb_colors.dart';
import '../../app/theme/darb_tokens.dart';
import 'darb_button.dart';
import 'darb_row.dart';

/// A scrolling page under one large title. Everything hangs from the starting
/// margin; wide windows leave the far side empty.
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
                    alignment: AlignmentDirectional.centerStart,
                  ),
                ),
              Semantics(
                header: true,
                // Already several times the size of text: growing it with the
                // rest would only break the word.
                child: MediaQuery.withClampedTextScaling(
                  maxScaleFactor: 1.2,
                  child: Text(
                    title,
                    style: Theme.of(context).textTheme.displaySmall,
                  ),
                ),
              ),
              const SizedBox(height: DarbSpace.xxl),
              ...children,
            ],
          ),
        ),
      ),
    ),
  );
}

/// A part of a page, opened by a rule. On wide windows the title moves beside
/// the content.
class DarbSection extends StatelessWidget {
  const DarbSection({required this.child, this.title, super.key});

  final String? title;
  final Widget child;

  @override
  Widget build(BuildContext context) => Container(
    margin: const EdgeInsets.only(bottom: DarbSpace.xxl),
    decoration: BoxDecoration(
      border: Border(
        top: BorderSide(color: context.colors.ink, width: DarbSize.rule),
      ),
    ),
    child: LayoutBuilder(
      builder: (context, constraints) {
        final title = this.title == null
            ? null
            : Semantics(
                header: true,
                child: Text(
                  this.title!,
                  style: Theme.of(context).textTheme.titleSmall,
                ),
              );
        const top = EdgeInsets.only(top: DarbSpace.lg);
        // Rows bring their own space above, so the first one already lines up.
        final content = child is DarbRowGroup
            ? child
            : Padding(padding: top, child: child);
        if (title == null) return content;
        if (constraints.maxWidth >= DarbBreakpoint.section) {
          return Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Expanded(
                child: Padding(padding: top, child: title),
              ),
              const SizedBox(width: DarbSpace.xl),
              Expanded(flex: 2, child: content),
            ],
          );
        }
        return Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Padding(padding: top, child: title),
            content,
          ],
        );
      },
    ),
  );
}
