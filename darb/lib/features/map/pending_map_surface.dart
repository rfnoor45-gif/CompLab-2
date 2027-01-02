import 'dart:math' as math;

import 'package:material_ui/material_ui.dart';

import '../../app/localization/localization.dart';
import '../../app/theme/darb_colors.dart';
import '../../app/theme/darb_tokens.dart';
import '../../shared/widgets/darb_folio.dart';
import 'map_surface.dart';

/// Stands where the map will be until Phase 02. It sets the number of that phase
/// like a poster and says that the map is not connected. It draws nothing that
/// could be taken for geography.
class PendingMapSurface implements MapSurface {
  const PendingMapSurface();

  static const int _phase = 2;

  /// Below this the number is no longer a poster, only clutter.
  static const double _minFolio = 64;

  @override
  Widget build(BuildContext context, {required EdgeInsets obscured}) {
    final text = Theme.of(context).textTheme;
    return ColoredBox(
      color: context.colors.background,
      child: CustomPaint(
        painter: _ColumnsPainter(context.colors.line),
        child: Padding(
          padding:
              obscured +
              const EdgeInsets.fromLTRB(
                DarbSpace.lg,
                DarbSpace.lg,
                DarbSpace.lg,
                0,
              ),
          child: LayoutBuilder(
            builder: (context, constraints) {
              // Two lines of title and three of text, at the current text size.
              final words = MediaQuery.textScalerOf(context).scale(152);
              final folio = math.min(
                constraints.maxHeight - words - DarbSpace.lg,
                // As wide as the columns allow.
                constraints.maxWidth / DarbFolio.widthFor(1),
              );
              return Stack(
                fit: StackFit.expand,
                children: [
                  if (folio >= _minFolio)
                    Align(
                      alignment: AlignmentDirectional.topStart,
                      child: DarbFolio(phase: _phase, height: folio),
                    ),
                  Align(
                    alignment: AlignmentDirectional.bottomStart,
                    // Scrolls only when very large text meets a very short
                    // window.
                    child: SingleChildScrollView(
                      reverse: true,
                      // Opaque, so that no column line runs through the words.
                      child: ColoredBox(
                        color: context.colors.background,
                        child: SizedBox(
                          width: double.infinity,
                          child: MergeSemantics(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              mainAxisSize: MainAxisSize.min,
                              children: [
                                Text(
                                  context.l10n.mapPendingTitle,
                                  style: text.headlineMedium,
                                ),
                                const SizedBox(height: DarbSpace.sm),
                                ConstrainedBox(
                                  constraints: const BoxConstraints(
                                    maxWidth: 400,
                                  ),
                                  child: Text(
                                    context.l10n.mapPendingBody,
                                    style: text.bodyMedium,
                                  ),
                                ),
                                const SizedBox(height: DarbSpace.lg),
                              ],
                            ),
                          ),
                        ),
                      ),
                    ),
                  ),
                ],
              );
            },
          ),
        ),
      ),
    );
  }
}

/// The four columns of the page grid. On phones they stand over the columns of
/// the navigation bar.
class _ColumnsPainter extends CustomPainter {
  const _ColumnsPainter(this.colour);

  static const int _columns = 4;

  final Color colour;

  @override
  void paint(Canvas canvas, Size size) {
    final paint = Paint()
      ..color = colour
      ..strokeWidth = DarbSize.hairline;
    for (var i = 1; i < _columns; i++) {
      final x = size.width * i / _columns;
      canvas.drawLine(Offset(x, 0), Offset(x, size.height), paint);
    }
  }

  @override
  bool shouldRepaint(_ColumnsPainter oldDelegate) =>
      oldDelegate.colour != colour;
}
