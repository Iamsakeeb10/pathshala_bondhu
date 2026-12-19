/// Whether [url] is a real photo the UI should load (not a backend placeholder).
///
/// APIs often return a generic `no-photo` image instead of null. Callers should
/// treat a `false` result like a missing avatar and show the hexagon default.
bool isUsableAvatarUrl(String? url) {
  if (url == null) return false;
  final trimmed = url.trim();
  if (trimmed.isEmpty) return false;
  final lower = trimmed.toLowerCase();
  const placeholders = [
    'no-photo',
    'nophoto',
    'default-avatar',
    'default_avatar',
    'placeholder',
    'avatar-default',
    'avatar_default',
  ];
  for (final token in placeholders) {
    if (lower.contains(token)) return false;
  }
  return true;
}
