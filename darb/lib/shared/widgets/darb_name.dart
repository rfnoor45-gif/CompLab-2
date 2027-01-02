import 'package:intl/intl.dart' as intl;
import 'package:material_ui/material_ui.dart';

/// Text that a person typed, such as the name of a place.
///
/// It is laid out in the direction of its own letters. Otherwise an English
/// name in the Arabic interface would have its brackets and full stops moved to
/// the wrong end, and the reverse. It still starts on the same side as
/// everything around it.
///
/// It wraps to three lines before it is cut: addresses by landmark often differ
/// only towards the end.
class DarbName extends StatelessWidget {
  const DarbName(this.name, {this.style, this.maxLines = 3, super.key});

  final String name;
  final TextStyle? style;
  final int maxLines;

  @override
  Widget build(BuildContext context) => Text(
    name,
    maxLines: maxLines,
    overflow: TextOverflow.ellipsis,
    style: style,
    textDirection: intl.Bidi.detectRtlDirectionality(name)
        ? TextDirection.rtl
        : TextDirection.ltr,
    textAlign: Directionality.of(context) == TextDirection.rtl
        ? TextAlign.right
        : TextAlign.left,
  );
}

extension DarbNameIsolation on String {
  /// Wraps typed text so that it can't reorder the sentence it is put into.
  String get isolated => '\u2068$this\u2069';
}
