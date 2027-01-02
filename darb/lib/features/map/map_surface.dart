import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart';

/// The boundary between DARB and its map engine.
///
/// Everything in the app that shows a map goes through this interface. Phase 02
/// adds a MapLibre implementation and passes it to `AppDependencies` in place
/// of `PendingMapSurface`; no screen has to change for the map to appear.
///
/// Camera control, markers and gestures are left out on purpose. Phase 02
/// defines them against the real engine.
abstract interface class MapSurface {
  /// Builds the surface. It must fill the space it is given.
  ///
  /// [obscured] is the part covered by interface on top of the map. The engine
  /// keeps its attribution and the camera's point of interest out of it. It
  /// changes on every frame while the home sheet is dragged, so listen to it
  /// and move the camera; don't rebuild the map for it.
  Widget build(
    BuildContext context, {
    required ValueListenable<EdgeInsets> obscured,
  });
}
