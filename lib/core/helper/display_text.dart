/// Safe text helpers to avoid crashes from empty/null user data at scale.
class DisplayText {
  const DisplayText._();

  static String valueOrPlaceholder(String? value, {String placeholder = '—'}) {
    final trimmed = value?.trim();
    if (trimmed == null || trimmed.isEmpty) return placeholder;
    return trimmed;
  }

  static String initialsFromName(String? name, {String fallback = 'PT'}) {
    final trimmed = name?.trim() ?? '';
    if (trimmed.isEmpty) return fallback;

    final parts = trimmed
        .split(RegExp(r'\s+'))
        .where((part) => part.isNotEmpty)
        .toList();

    if (parts.isEmpty) return fallback;
    if (parts.length >= 2) {
      return '${parts[0][0]}${parts[1][0]}'.toUpperCase();
    }
    return parts.first[0].toUpperCase();
  }
}
