import 'package:material_ui/material_ui.dart';

import '../../app/localization/localization.dart';
import '../../app/theme/darb_colors.dart';
import '../../app/theme/darb_tokens.dart';
import '../../shared/widgets/darb_button.dart';
import '../../shared/widgets/darb_notice.dart';
import '../../shared/widgets/darb_page.dart';
import 'trip_draft_controller.dart';

/// Where a trip is set up. Phase 04 adds routes below the two stops.
class TripScreen extends StatelessWidget {
  const TripScreen({
    required this.trip,
    required this.onPickOrigin,
    required this.onPickDestination,
    super.key,
  });

  final TripDraftController trip;
  final VoidCallback onPickOrigin;
  final VoidCallback onPickDestination;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    return ListenableBuilder(
      listenable: trip,
      builder: (context, _) => DarbPage(
        title: l10n.tripTitle,
        children: [
          DarbSection(
            child: Row(
              children: [
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      _Stop(
                        label: l10n.tripFrom,
                        name: trip.origin,
                        emptyText: l10n.tripSetOrigin,
                        isDestination: false,
                        onTap: onPickOrigin,
                      ),
                      const Padding(
                        padding: EdgeInsetsDirectional.only(
                          start: _Stop.railWidth,
                        ),
                        child: Divider(),
                      ),
                      _Stop(
                        label: l10n.tripTo,
                        name: trip.destination,
                        emptyText: l10n.tripSetDestination,
                        isDestination: true,
                        onTap: onPickDestination,
                      ),
                    ],
                  ),
                ),
                DarbIconButton(
                  icon: Icons.swap_vert_sharp,
                  label: l10n.tripSwap,
                  onPressed: trip.isEmpty ? null : trip.swap,
                  alignment: AlignmentDirectional.centerEnd,
                ),
              ],
            ),
          ),
          DarbSection(
            child: DarbNotice(
              phase: 4,
              title: l10n.tripPendingTitle,
              body: l10n.tripPendingBody,
            ),
          ),
          if (trip.destination == null)
            DarbButton.sign(
              label: l10n.tripSetDestination,
              onPressed: onPickDestination,
            ),
          if (!trip.isEmpty)
            DarbButton.quiet(label: l10n.tripClear, onPressed: trip.clear),
        ],
      ),
    );
  }
}

/// One end of the trip, with its stretch of the line that joins both.
class _Stop extends StatelessWidget {
  const _Stop({
    required this.label,
    required this.name,
    required this.emptyText,
    required this.isDestination,
    required this.onTap,
  });

  /// The line stands on the page margin, and the text beside it.
  static const double _lineWidth = 12;
  static const double railWidth = _lineWidth + DarbSpace.lg;

  final String label;
  final String? name;
  final String emptyText;
  final bool isDestination;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final c = context.colors;
    final text = Theme.of(context).textTheme;
    return MergeSemantics(
      child: Semantics(
        button: true,
        child: InkWell(
          onTap: onTap,
          child: IntrinsicHeight(
            child: Row(
              children: [
                SizedBox(
                  width: _lineWidth,
                  child: CustomPaint(
                    size: Size.infinite,
                    painter: _StopPainter(
                      line: c.ink,
                      node: isDestination ? c.accent : c.ink,
                      isDestination: isDestination,
                    ),
                  ),
                ),
                const SizedBox(width: railWidth - _lineWidth),
                Expanded(
                  child: Padding(
                    padding: const EdgeInsets.symmetric(vertical: DarbSpace.lg),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(label, style: text.labelMedium),
                        Text(
                          name ?? emptyText,
                          maxLines: 3,
                          overflow: TextOverflow.ellipsis,
                          // Weight tells a name from an empty place.
                          style: name == null
                              ? text.titleLarge!.copyWith(
                                  color: c.inkMuted,
                                  fontWeight: FontWeight.w400,
                                )
                              : text.titleLarge,
                        ),
                      ],
                    ),
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

class _StopPainter extends CustomPainter {
  const _StopPainter({
    required this.line,
    required this.node,
    required this.isDestination,
  });

  static const double _radius = 6;

  final Color line;
  final Color node;
  final bool isDestination;

  @override
  void paint(Canvas canvas, Size size) {
    final centre = size.center(Offset.zero);
    final stroke = Paint()
      ..color = line
      ..strokeWidth = 2;
    if (isDestination) {
      canvas
        ..drawLine(
          Offset(centre.dx, -DarbSize.hairline),
          centre.translate(0, -_radius),
          stroke,
        )
        ..drawRect(
          Rect.fromCircle(center: centre, radius: _radius),
          Paint()..color = node,
        );
    } else {
      canvas
        ..drawLine(
          centre.translate(0, _radius),
          Offset(centre.dx, size.height),
          stroke,
        )
        ..drawCircle(
          centre,
          _radius - 1,
          Paint()
            ..color = node
            ..style = PaintingStyle.stroke
            ..strokeWidth = 2,
        );
    }
  }

  @override
  bool shouldRepaint(_StopPainter oldDelegate) =>
      oldDelegate.line != line ||
      oldDelegate.node != node ||
      oldDelegate.isDestination != isDestination;
}
