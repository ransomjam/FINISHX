import 'dart:convert';
import 'dart:io';

/// Resolves actual course thumbnails from course URLs (YouTube video thumbnails,
/// OpenGraph `og:image` / `twitter:image` tags, and live page screenshot fallback).
abstract final class CourseThumbnailResolver {
  static final Map<String, String> _runtimeCache = <String, String>{};

  static final RegExp _youtubeRegex = RegExp(
    r'(?:youtube\.com\/(?:watch\?v=|embed\/|shorts\/)|youtu\.be\/)([A-Za-z0-9_-]{11})',
    caseSensitive: false,
  );

  static final List<RegExp> _ogMetaPatterns = [
    RegExp(
      r'''<meta[^>]+property=["']og:image["'][^>]+content=["']([^"']+)["']''',
      caseSensitive: false,
    ),
    RegExp(
      r'''<meta[^>]+content=["']([^"']+)["'][^>]+property=["']og:image["']''',
      caseSensitive: false,
    ),
    RegExp(
      r'''<meta[^>]+name=["']twitter:image(?::src)?["'][^>]+content=["']([^"']+)["']''',
      caseSensitive: false,
    ),
    RegExp(
      r'''<meta[^>]+content=["']([^"']+)["'][^>]+name=["']twitter:image(?::src)?["']''',
      caseSensitive: false,
    ),
  ];

  /// Extracts a YouTube high-quality thumbnail directly if [courseUrl] is a YouTube link.
  static String? extractYouTubeThumbnail(String courseUrl) {
    final match = _youtubeRegex.firstMatch(courseUrl);
    if (match != null) {
      final videoId = match.group(1);
      if (videoId != null && videoId.isNotEmpty) {
        return 'https://img.youtube.com/vi/$videoId/hqdefault.jpg';
      }
    }
    return null;
  }

  /// Synchronously resolves the best immediate thumbnail URL for [courseUrl].
  static String? resolveImmediate(
    String courseUrl, {
    String? preResolvedThumbnailUrl,
  }) {
    final yt = extractYouTubeThumbnail(courseUrl);
    if (yt != null) return yt;

    final pre = preResolvedThumbnailUrl?.trim();
    if (pre != null && pre.isNotEmpty) {
      return pre;
    }

    return _runtimeCache[courseUrl];
  }

  /// Dynamically resolves `og:image` / `twitter:image` from [courseUrl] if no
  /// immediate thumbnail URL is known.
  static Future<String?> resolveAsync(
    String courseUrl, {
    String? preResolvedThumbnailUrl,
  }) async {
    final immediate = resolveImmediate(
      courseUrl,
      preResolvedThumbnailUrl: preResolvedThumbnailUrl,
    );
    if (immediate != null && immediate.isNotEmpty) {
      return immediate;
    }
    if (courseUrl.trim().isEmpty) return null;

    HttpClient? client;
    try {
      final uri = Uri.tryParse(courseUrl.trim());
      if (uri == null || (!uri.isScheme('http') && !uri.isScheme('https'))) {
        return null;
      }

      client = HttpClient()..connectionTimeout = const Duration(seconds: 5);
      final req = await client.getUrl(uri);
      req.headers.set(
        HttpHeaders.userAgentHeader,
        'Mozilla/5.0 (Linux; Android 13) AppleWebKit/537.36 Chrome/124.0.0.0 Mobile Safari/537.36',
      );
      final resp = await req.close().timeout(const Duration(seconds: 6));
      if (resp.statusCode >= 200 && resp.statusCode < 300) {
        final bytes = <int>[];
        await for (final chunk in resp) {
          bytes.addAll(chunk);
          if (bytes.length > 180000) break;
        }
        final html = utf8.decode(bytes, allowMalformed: true);
        for (final pat in _ogMetaPatterns) {
          final match = pat.firstMatch(html);
          if (match != null) {
            final raw = match.group(1)?.replaceAll('&amp;', '&').trim();
            if (raw != null &&
                raw.isNotEmpty &&
                !raw.toLowerCase().endsWith('.svg')) {
              final resolved = uri.resolve(raw).toString();
              _runtimeCache[courseUrl] = resolved;
              return resolved;
            }
          }
        }
      }
    } catch (_) {
      // Fallback below
    } finally {
      client?.close();
    }

    final fallback =
        'https://api.microlink.io/?url=${Uri.encodeComponent(courseUrl)}&screenshot=true&meta=false&embed=screenshot.url';
    _runtimeCache[courseUrl] = fallback;
    return fallback;
  }
}
