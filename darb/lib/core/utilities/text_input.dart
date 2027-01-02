import 'package:flutter/widgets.dart' show StringCharacters;

/// Longest place name DARB accepts. Room for a full Iraqi address by landmark,
/// and an end for text pasted by mistake.
const int maxPlaceNameLength = 120;

final RegExp _whitespace = RegExp(r'\s+');

/// Trims typed text, collapses runs of whitespace into single spaces, and cuts
/// it to [maxPlaceNameLength] without splitting a letter from its marks.
///
/// Arabic letter normalisation (alef and ya forms, tatweel, diacritics) belongs
/// to Phase 03 and is deliberately not attempted here.
String cleanTypedText(String input) => input
    .trim()
    .replaceAll(_whitespace, ' ')
    .characters
    .take(maxPlaceNameLength)
    .toString()
    .trimRight();
