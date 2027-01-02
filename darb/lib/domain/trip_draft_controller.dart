import 'package:flutter/foundation.dart';

/// The two ends of a trip.
enum TripStop { origin, destination }

/// The trip being prepared: two names the person typed.
///
/// Phase 03 replaces the plain names with located places, and Phase 04 reads
/// this draft to calculate a route. It is not saved: a trip ends with the app.
class TripDraftController extends ChangeNotifier {
  String? _origin;
  String? _destination;

  String? get origin => _origin;
  String? get destination => _destination;
  bool get isEmpty => _origin == null && _destination == null;
  bool get isComplete => _origin != null && _destination != null;

  /// What to ask for next: where to, then where from. A complete trip is most
  /// often changed by its destination.
  TripStop get nextStop => _destination != null && _origin == null
      ? TripStop.origin
      : TripStop.destination;

  String? nameOf(TripStop stop) => switch (stop) {
    TripStop.origin => _origin,
    TripStop.destination => _destination,
  };

  void setStop(TripStop stop, String name) => switch (stop) {
    TripStop.origin => _update(name, _destination),
    TripStop.destination => _update(_origin, name),
  };

  void swap() => _update(_destination, _origin);

  void clear() => _update(null, null);

  void _update(String? origin, String? destination) {
    if (origin == _origin && destination == _destination) return;
    _origin = origin;
    _destination = destination;
    notifyListeners();
  }
}
