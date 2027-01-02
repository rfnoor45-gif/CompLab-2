/// Place names for stress-testing the interface.
///
/// Each one is something a person in Iraq could really type or paste. They are
/// test input, not map data, and never reach a release build: only
/// `break_ui.dart` and the tests import this file.
enum SamplePlaces {
  /// Names that make any layout look good.
  demo(
    label: 'Demo',
    origin: 'الكرادة',
    destination: 'شارع المتنبي',
    recent: ['شارع المتنبي', 'ساحة التحرير', 'المنصور', 'الأعظمية'],
  ),

  /// One difficulty per entry, and the hardest first, where they are on screen.
  worst(
    label: 'Worst case',
    origin: _addressByLandmark,
    destination: _englishInBrackets,
    recent: [
      _addressByLandmark,
      _englishInBrackets,
      _sharedLink,
      // Two letters: leaves a row nearly empty.
      'حي',
      // A house number on its own.
      '7',
      // Vowel marks above and below: clipped by tight line heights.
      'جِسْرُ الشُّهَدَاءِ',
      // Kurdish letters that not every Arabic font has.
      'هەولێر، شەقامی گوڵان',
      _unbroken,
    ],
  ),

  /// A new person, or one who has cleared everything.
  empty(label: 'Empty', recent: []),

  /// Exactly one of everything.
  one(label: 'One', destination: 'الكاظمية', recent: ['الكاظمية']);

  const SamplePlaces({
    required this.label,
    required this.recent,
    this.origin,
    this.destination,
  });

  final String label;
  final String? origin;
  final String? destination;
  final List<String> recent;

  /// How addresses are usually given: by what is nearby. Close to the longest
  /// name DARB accepts.
  static const String _addressByLandmark =
      'حي الجامعة، شارع الربيع، محلة 635، زقاق 14، دار 22، قرب جامع الملا حويش، '
      'خلف صيدلية النور، مقابل مدرسة الفارابي';

  /// English inside the Arabic interface, ending in a bracket and a full stop
  /// that must not jump to the other end.
  static const String _englishInBrackets =
      'Baghdad Medical City Teaching Hospital (Gate 3, Bab al-Muadham).';

  /// What people paste when asked for a place. It has nowhere to wrap.
  static const String _sharedLink =
      'https://maps.example.com/place/33.3152,44.3661?share=9f8e7d6c5b4a4c3d8e2f';

  /// A word without spaces, from a fast typist.
  static const String _unbroken = 'مستشفىالكاظميةالتعليميقربالجسر';
}
