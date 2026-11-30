final _brRegex = RegExp(r'<br\s*/?>', caseSensitive: false);
final _trailingRefRegex = RegExp(r'#\d[\w.:;\-,\s]*$');
final _inlineRefRegex = RegExp(r'#\d+:\d+\s*');
final _templateTokenRegex = RegExp(r'\$\d+\b');
final _multiSpaceRegex = RegExp(r'\s+');
// Exclude `?` — MacQul uses `?…?` as quotes; stripping space before `?`
// previously produced visible `$1` via Dart's non-expanding replaceAll.
final _spaceBeforePunctRegex = RegExp(r'\s+([,.;:!])');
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
    // Remove any leftover template tokens from source packs.
    text = text.replaceAll(_templateTokenRegex, '');
    text = text.replaceAll('<<', '“').replaceAll('>>', '”');
    text = text.replaceAll(_multiSpaceRegex, ' ');
    // IMPORTANT: Dart String.replaceAll does NOT expand `$1` backrefs — it
    // inserts the literal characters "$1". Always use replaceAllMapped here.
    text = text
        .replaceAllMapped(_spaceBeforePunctRegex, (m) => m.group(1) ?? '')
        .trim();
    // Final safety net for any leftover `$1`-style tokens.
    text = text.replaceAll(_templateTokenRegex, '');
    text = text.replaceAll(_multiSpaceRegex, ' ').trim();
  }

  if (_cleanCache.length > 1500) {
    _cleanCache.clear();
  }
  _cleanCache[raw] = text;
  return text;
}

/// Clears the in-memory clean-text cache (useful after cleaner bugfixes).
void clearVerseTextCache() => _cleanCache.clear();
