import 'package:flutter/rendering.dart';
import 'package:flutter/scheduler.dart';
import 'package:flutter/widgets.dart';

/// Reports the height of its child after each layout that changes it.
///
/// The home sheet must never be lowered past its search bar, and how high that
/// is depends on language and text size, so it can't be a constant.
class MeasuredHeight extends SingleChildRenderObjectWidget {
  const MeasuredHeight({
    required this.onChanged,
    required Widget super.child,
    super.key,
  });

  final ValueChanged<double> onChanged;

  @override
  RenderObject createRenderObject(BuildContext context) =>
      _RenderMeasuredHeight(onChanged);

  @override
  void updateRenderObject(
    BuildContext context,
    covariant RenderObject renderObject,
  ) => (renderObject as _RenderMeasuredHeight).onChanged = onChanged;
}

class _RenderMeasuredHeight extends RenderProxyBox {
  _RenderMeasuredHeight(this.onChanged);

  ValueChanged<double> onChanged;
  double? _reported;

  @override
  void performLayout() {
    super.performLayout();
    if (size.height == _reported) return;
    final height = _reported = size.height;
    SchedulerBinding.instance.addPostFrameCallback((_) {
      if (attached) onChanged(height);
    });
  }
}
