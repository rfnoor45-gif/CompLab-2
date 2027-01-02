import 'package:material_ui/material_ui.dart';

import '../../app/theme/darb_colors.dart';
import '../../app/theme/darb_tokens.dart';

/// A rounded area that stands out by its fill and, over the map, its shadow.
/// It has no border.
class DarbSurface extends StatelessWidget {
  const DarbSurface({
    required this.child,
    this.radius = DarbRadius.lg,
    this.elevation = DarbElevation.flat,
    this.colour,
    super.key,
  });

  final Widget child;
  final double radius;
  final DarbElevation elevation;
  final Color? colour;

  @override
  Widget build(BuildContext context) {
    final shape = BorderRadius.all(Radius.circular(radius));
    return DecoratedBox(
      decoration: BoxDecoration(
        borderRadius: shape,
        boxShadow: elevation.shadows(context.colors.shadow),
      ),
      child: Material(
        color: colour ?? context.colors.surface,
        borderRadius: shape,
        clipBehavior: Clip.antiAlias,
        child: child,
      ),
    );
  }
}

/// Lets its child give way slightly under a finger.
///
/// Listens without taking part in gestures, so the control inside still
/// decides what counts as a tap.
class DarbPressable extends StatefulWidget {
  const DarbPressable({required this.child, this.enabled = true, super.key});

  final Widget child;
  final bool enabled;

  @override
  State<DarbPressable> createState() => _DarbPressableState();
}

class _DarbPressableState extends State<DarbPressable> {
  bool _pressed = false;

  void _set(bool pressed) {
    if (pressed != _pressed) setState(() => _pressed = pressed);
  }

  @override
  Widget build(BuildContext context) => Listener(
    onPointerDown: widget.enabled ? (_) => _set(true) : null,
    onPointerUp: (_) => _set(false),
    onPointerCancel: (_) => _set(false),
    child: AnimatedScale(
      scale: _pressed ? DarbMotion.pressedScale : 1,
      duration: context.motion(DarbMotion.quick),
      curve: DarbMotion.curve,
      child: widget.child,
    ),
  );
}

/// An icon on a soft fill. The tone tells categories apart; the words beside it
/// always say the same.
class DarbIconTile extends StatelessWidget {
  const DarbIconTile({required this.icon, this.tone, super.key});

  final IconData icon;
  final DarbTone? tone;

  @override
  Widget build(BuildContext context) {
    final tone = this.tone ?? context.colors.neutralTone;
    return ExcludeSemantics(
      child: Container(
        width: DarbSize.iconTile,
        height: DarbSize.iconTile,
        decoration: BoxDecoration(
          color: tone.soft,
          borderRadius: const BorderRadius.all(Radius.circular(DarbRadius.sm)),
        ),
        child: Icon(icon, size: 22, color: tone.ink),
      ),
    );
  }
}
