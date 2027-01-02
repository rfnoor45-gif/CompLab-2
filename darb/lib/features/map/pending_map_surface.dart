import 'dart:math' as math;

import 'package:material_ui/material_ui.dart';

import '../../app/localization/localization.dart';
import '../../app/theme/darb_colors.dart';
import '../../app/theme/darb_tokens.dart';
import '../../shared/widgets/darb_mark.dart';
import 'map_surface.dart';

/// Stands where the map will be until Phase 02. It shows the DARB mark and says
/// that the map is not connected. It draws nothing that could be taken for
/// geography.
class PendingMapSurface implements MapSurface {
  const PendingMapSurface();

  @override
  Widget build(BuildContext context, {required EdgeInsets obscured}) {
    final c = context.colors;
    final text = Theme.of(context).textTheme;
    return ColoredBox(
      color: c.background,
      child: Stack(
        fit: StackFit.expand,
        children: [
          RepaintBoundary(
            child: CustomPaint(
              painter: _GreatBendPainter(
                road: c.surfaceRaised,
                destination: c.line,
                top: obscured.top,
              ),
            ),
          ),
          Padding(
            padding: obscured + const EdgeInsets.all(DarbSpace.lg),
            child: Align(
              alignment: AlignmentDirectional.bottomStart,
              // Scrolls only when very large text meets a very short window.
              child: SingleChildScrollView(
                reverse: true,
                child: ConstrainedBox(
                  constraints: const BoxConstraints(maxWidth: 400),
                  child: MergeSemantics(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Text(
                          context.l10n.mapPendingTitle,
                          style: text.headlineMedium,
                        ),
                        const SizedBox(height: DarbSpace.xs),
                        Text(
                          context.l10n.mapPendingBody,
                          style: text.bodyMedium,
                        ),
                      ],
                    ),
                  ),
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}

/// The DARB mark at architectural scale, without its red: on this screen red
/// belongs to the primary action.
class _GreatBendPainter extends CustomPainter {
  const _GreatBendPainter({
    required this.road,
    required this.destination,
    required this.top,
  });

  final Color road;
  final Color destination;
  final double top;

  /// Room kept for the text below the mark.
  static const double _textHeight = 150;

  @override
  void paint(Canvas canvas, Size size) {
    final height = size.height - top - _textHeight;
    final side = math.min(size.width, height);
    // Too short a window for both: the message matters more than the mark.
    if (side < 96) return;

    canvas
      ..translate((size.width - side) / 2, top + (height - side) / 2)
      ..scale(side / DarbMarkGeometry.box);
    final paint = Paint()
      ..style = PaintingStyle.stroke
      ..strokeWidth = DarbMarkGeometry.stroke;
    canvas
      ..drawPath(DarbMarkGeometry.road(), paint..color = road)
      ..drawPath(DarbMarkGeometry.destination(), paint..color = destination);
  }

  @override
  bool shouldRepaint(_GreatBendPainter oldDelegate) =>
      oldDelegate.road != road ||
      oldDelegate.destination != destination ||
      oldDelegate.top != top;
}
