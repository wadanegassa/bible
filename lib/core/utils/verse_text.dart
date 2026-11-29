final _brRegex = RegExp(r'<br\s*/?>', caseSensitive: false);
final _trailingRefRegex = RegExp(r'#\d[\w.:;\-,\s]*$');
final _inlineRefRegex = RegExp(r'#\d+:\d+\s*');
final _templateTokenRegex = RegExp(r'\$\d+\b');
final _multiSpaceRegex = RegExp(r'\s+');
final _spaceBeforePunctRegex = RegExp(r'\s+([,.;:!?])');
final Map<String, String> _cleanCache = <String, String>{};

/// Cleans packed Bible text for calm on-screen reading across all versions.
String cleanVerseText(String raw) {
  final cached = _cleanCache[raw];
  if (cached != null) return cached;

  var text = raw.trim();
  if (text.isNotEmpty) {
    text = text.replaceAll(_brRegex, ' ');
    text = text.replaceAll(_trailingRefRegex, '');
    text = text.replaceAll(_inlineRefRegex, '');
    text = text.replaceAll(_templateTokenRegex, '');
    text = text.replaceAll('<<', '“').replaceAll('>>', '”');
    text = text.replaceAll(_multiSpaceRegex, ' ');
    text = text.replaceAll(_spaceBeforePunctRegex, r'$1').trim();
  }

  if (_cleanCache.length > 1500) {
    _cleanCache.clear();
  }
  _cleanCache[raw] = text;
  return text;
}
