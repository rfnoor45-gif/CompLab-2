import 'package:flutter/foundation.dart';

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

  void setOrigin(String name) => _update(name, _destination);

  void setDestination(String name) => _update(_origin, name);

  void swap() => _update(_destination, _origin);

  void clear() => _update(null, null);

  void _update(String? origin, String? destination) {
    if (origin == _origin && destination == _destination) return;
    _origin = origin;
    _destination = destination;
    notifyListeners();
  }
}
