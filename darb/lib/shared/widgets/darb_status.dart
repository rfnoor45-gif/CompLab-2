import 'package:material_ui/material_ui.dart';

import '../../app/theme/darb_colors.dart';
import '../../app/theme/darb_tokens.dart';
import 'darb_surface.dart';

/// Says plainly what isn't available yet and when it arrives.
class DarbNotice extends StatelessWidget {
  const DarbNotice({required this.body, this.title, super.key});

  final String? title;
  final String body;

  @override
  Widget build(BuildContext context) {
    final text = Theme.of(context).textTheme;
    return DecoratedBox(
      decoration: BoxDecoration(
        color: context.colors.field,
        borderRadius: const BorderRadius.all(Radius.circular(DarbRadius.md)),
      ),
      child: Padding(
        padding: const EdgeInsets.all(DarbSpace.lg),
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            ExcludeSemantics(
              child: Icon(
                Icons.schedule_rounded,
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

/// Stands where content will be once there is some.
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
  Widget build(BuildContext context) {
    final text = Theme.of(context).textTheme;
    return DarbSurface(
      child: Padding(
        padding: const EdgeInsets.all(DarbSpace.lg),
        child: Row(
          children: [
            DarbIconTile(icon: icon),
            const SizedBox(width: DarbSpace.md),
            Expanded(
              child: MergeSemantics(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(title, style: text.titleSmall),
                    Text(body, style: text.bodySmall),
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
