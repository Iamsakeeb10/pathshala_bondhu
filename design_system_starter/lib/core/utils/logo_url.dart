/// Whether [url] is a real organisation logo the UI should load.
///
/// APIs may omit the logo, send blank/sentinel strings, or return a generic
/// placeholder path. Callers should treat a `false` result like a missing logo
/// and show a name-initial mark instead.
bool isUsableLogoUrl(String? url) {
  if (url == null) return false;
  final trimmed = url.trim();
  if (trimmed.isEmpty) return false;

  // Bundled assets remain supported by dashboard / organisation app bars.
  if (trimmed.startsWith('assets/')) return true;

  final uri = Uri.tryParse(trimmed);
  if (uri == null) return false;
  if (!(uri.isScheme('http') || uri.isScheme('https'))) return false;

  final lower = trimmed.toLowerCase();
  const placeholders = [
    'no-logo',
    'nologo',
    'default-logo',
    'default_logo',
    'placeholder',
    'logo-default',
    'logo_default',
  ];
  for (final token in placeholders) {
    if (lower.contains(token)) return false;
  }
  return true;
}
