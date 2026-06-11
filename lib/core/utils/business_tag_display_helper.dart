/// Formats business tag names for feed display (e.g. "@Pizza Hut @Dominos").
String formatBusinessTagsLine(Iterable<String> names) {
  return names
      .map((name) => name.trim())
      .where((name) => name.isNotEmpty)
      .map((name) => name.startsWith('@') ? name : '@$name')
      .join(' ');
}
