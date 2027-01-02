final RegExp _whitespace = RegExp(r'\s+');

/// Trims typed text and collapses runs of whitespace into single spaces.
///
/// Arabic letter normalisation (alef and ya forms, tatweel, diacritics) belongs
/// to Phase 03 and is deliberately not attempted here.
String cleanTypedText(String input) =>
    input.trim().replaceAll(_whitespace, ' ');
