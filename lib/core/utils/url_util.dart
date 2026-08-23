class UrlUtil {
  UrlUtil._();

  /// Normalizes DigitalOcean Spaces URLs coming back from the API, which show
  /// up in two different shapes:
  ///  1. Already-correct, subdomain-style, absolute:
  ///     "https://amani-dev.sfo3.digitaloceanspaces.com/upload/xxx.jpg"
  ///  2. Broken/relative, path-style, with the bucket name embedded mid-path:
  ///     "sfo3.digitaloceanspaces.com/amani-dev/upload/xxx.jpg"
  static String fixDigitalOceanUrl(String? url) {
    if (url == null || url.isEmpty) return '';
    var u = url.trim().replaceAll(' ', ''); // Also remove any accidental spaces

    if (u.startsWith('http://') || u.startsWith('https://')) return u;

    const bucket = 'amani-dev';

    // Shape 2: bucket embedded mid-path (path-style) -> strip it out and
    // rebuild as subdomain-style.
    if (u.contains('digitaloceanspaces.com/$bucket/')) {
      final afterBucket = u.replaceFirst(
        'digitaloceanspaces.com/$bucket/',
        'digitaloceanspaces.com/',
      );
      return 'https://$bucket.$afterBucket';
    }

    // Shape: relative URL already missing just the bucket subdomain.
    if (u.contains('digitaloceanspaces.com/')) {
      return 'https://$bucket.$u';
    }

    // Generic fallback: if it looks like a network URL (contains a dot and no
    // leading slash/protocol), ensure it has https:// prefix.
    if (!u.startsWith('/') && !u.startsWith('file:') && u.contains('.')) {
      return 'https://$u';
    }

    return u;
  }
}
