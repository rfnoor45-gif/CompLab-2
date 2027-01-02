import 'package:flutter/widgets.dart';

import '../../app/localization/localization.dart';
import '../../app/theme/darb_colors.dart';
import '../../app/theme/darb_tokens.dart';
import 'darb_logo.dart';

/// Loading state: the mark is driven from start to destination.
/// Stands still when the system asks for reduced motion.
class DarbLoading extends StatefulWidget {
  const DarbLoading({super.key, this.size = 72});

  final double size;

  @override
  State<DarbLoading> createState() => _DarbLoadingState();
}

class _DarbLoadingState extends State<DarbLoading>
    with SingleTickerProviderStateMixin {
  late final AnimationController _controller = AnimationController(
    vsync: this,
    duration: DarbMotion.loader,
  );

  // Starts complete, so the native launch screen hands over without a jump.
  late final Animation<double> _progress = TweenSequence<double>([
    TweenSequenceItem(tween: ConstantTween(1), weight: 20),
    TweenSequenceItem(
      tween: Tween<double>(
        begin: 0,
        end: 1,
      ).chain(CurveTween(curve: Curves.easeInOut)),
      weight: 60,
    ),
    TweenSequenceItem(tween: ConstantTween(1), weight: 20),
  ]).animate(_controller);

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    if (MediaQuery.disableAnimationsOf(context)) {
      _controller
        ..stop()
        ..value = 0;
    } else if (!_controller.isAnimating) {
      _controller.repeat();
    }
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => Semantics(
    label: context.l10n.loading,
    liveRegion: true,
    child: RepaintBoundary(
      child: CustomPaint(
        size: Size.square(widget.size),
        painter: DarbMarkPainter(
          ink: context.colors.ink,
          accent: context.colors.accent,
          progress: _progress,
        ),
      ),
    ),
  );
}
