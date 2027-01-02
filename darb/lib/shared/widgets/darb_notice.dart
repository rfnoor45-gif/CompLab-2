import 'package:material_ui/material_ui.dart';

import '../../app/theme/darb_colors.dart';
import '../../app/theme/darb_tokens.dart';

/// Says plainly that part of DARB is still being built, and what will come.
class DarbNotice extends StatelessWidget {
  const DarbNotice({required this.body, this.title, super.key});

  final String? title;
  final String body;

  @override
  Widget build(BuildContext context) {
    final text = Theme.of(context).textTheme;
    return DecoratedBox(
      decoration: BoxDecoration(
        color: context.colors.surfaceRaised,
        borderRadius: const BorderRadius.all(
          Radius.circular(DarbRadius.control),
        ),
      ),
      child: Padding(
        padding: const EdgeInsets.all(DarbSpace.lg),
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            ExcludeSemantics(
              child: Icon(
                Icons.construction_sharp,
                size: DarbSize.iconSmall,
                color: context.colors.inkMuted,
              ),
            ),
            const SizedBox(width: DarbSpace.md),
            Expanded(
              child: MergeSemantics(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    if (title != null) Text(title!, style: text.titleSmall),
                    Text(body, style: text.bodyMedium),
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
