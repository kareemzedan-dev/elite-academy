import 'package:flutter/material.dart';
import 'package:elite_academy/core/network/api_constants.dart';
import 'package:elite_academy/core/utils/course_image_placeholders.dart';

/// Resolves and displays either a network URL or a local asset path.
///
/// - Remote http(s) URL (from the API) → [Image.network]
/// - Relative API path (e.g. `/uploads/...`) → resolved against [ApiConstants.baseUrl]
/// - Local asset path → [Image.asset]
/// - Empty / null / placeholder hosts (example.com) → category-aware local fallback
/// - Network or asset load failure → category-aware local fallback
///
/// Callers should pass the raw URL from the backend entity (e.g. `thumbnailUrl`).
/// Do not pre-replace course URLs with a shared static asset in cubits/mappers.
class AppRemoteImage extends StatelessWidget {
  const AppRemoteImage({
    super.key,
    required this.src,
    this.width,
    this.height,
    this.fit = BoxFit.cover,
    this.borderRadius,
    this.matchTextDirection = false,
    this.placeholder,
    this.categoryId,
    this.categoryHint,
    this.titleHint,
    this.fallbackSeed,
  });

  final String src;
  final double? width;
  final double? height;
  final BoxFit fit;
  final BorderRadius? borderRadius;
  final bool matchTextDirection;

  /// Explicit override. When null, a category/seed-based local asset is used.
  final String? placeholder;

  /// Optional catalog category id for themed fallbacks.
  final String? categoryId;

  /// Optional category name / icon hint (`Programming`, `code`, …).
  final String? categoryHint;

  /// Optional course title used only for keyword fallback matching.
  final String? titleHint;

  /// Stable seed (usually course id) so unknown categories still vary.
  final String? fallbackSeed;

  String get _resolvedPlaceholder =>
      placeholder ??
      CourseImagePlaceholders.resolve(
        categoryId: categoryId,
        categoryHint: categoryHint,
        titleHint: titleHint,
        seed: fallbackSeed ?? src,
      );

  /// True when [src] is an absolute http(s) URL that is safe to load.
  static bool isUsableNetworkUrl(String? src) {
    final normalized = normalizeUrl(src);
    if (normalized == null) return false;
    final uri = Uri.tryParse(normalized);
    if (uri == null || !uri.hasScheme || !uri.hasAuthority) return false;
    if (uri.scheme != 'http' && uri.scheme != 'https') return false;
    if (uri.host.isEmpty) return false;
    if (_isBlockedPlaceholderHost(uri.host)) return false;
    return true;
  }

  static bool _isBlockedPlaceholderHost(String host) {
    final h = host.toLowerCase();
    return h == 'example.com' ||
        h.endsWith('.example.com') ||
        h == 'example.org' ||
        h.endsWith('.example.org') ||
        h == 'placeholder.com' ||
        h == 'via.placeholder.com';
  }

  static bool isAssetPath(String? src) {
    if (src == null || src.trim().isEmpty) return false;
    final value = src.trim();
    // Never treat a remote URL as an asset (even if the host is unreachable).
    if (value.contains('://')) return false;
    if (isUsableNetworkUrl(value)) return false;
    if (_isDeprecatedCourseThumbnail(value)) return false;
    return value.startsWith('assets/') || value.startsWith('packages/');
  }

  /// Old digital-marketing cover — never use as a course placeholder.
  static bool _isDeprecatedCourseThumbnail(String path) {
    return path.replaceAll('\\', '/').endsWith('course_thumbnail.png');
  }

  /// Normalizes an API image field into an absolute URL, asset path, or null.
  ///
  /// - Absolute http(s) → unchanged
  /// - Root-relative (`/uploads/...`) → `[baseUrl]/uploads/...`
  /// - Relative without slash (`uploads/...`) → `[baseUrl]/uploads/...`
  /// - Empty / whitespace → null
  static String? normalizeUrl(String? src) {
    final value = src?.trim() ?? '';
    if (value.isEmpty) return null;

    final absolute = Uri.tryParse(value);
    if (absolute != null &&
        absolute.hasScheme &&
        (absolute.scheme == 'http' || absolute.scheme == 'https') &&
        absolute.host.isNotEmpty) {
      return value;
    }

    final base = ApiConstants.baseUrl.replaceAll(RegExp(r'/$'), '');
    if (value.startsWith('/')) {
      return '$base$value';
    }

    // Relative API storage paths often omit the leading slash.
    if (value.startsWith('uploads/') || value.startsWith('static/')) {
      return '$base/$value';
    }

    return value;
  }

  /// Returns a network URL, an asset path, or a local fallback for display.
  ///
  /// Prefer passing the raw backend URL into [AppRemoteImage] and letting
  /// [build] handle fallbacks. This helper remains for call sites that need a
  /// concrete string (e.g. non-widget layers).
  static String resolveSrc(
    String? src, {
    String? placeholder,
    String? categoryId,
    String? categoryHint,
    String? titleHint,
    String? seed,
  }) {
    final fallback = placeholder ??
        CourseImagePlaceholders.resolve(
          categoryId: categoryId,
          categoryHint: categoryHint,
          titleHint: titleHint,
          seed: seed ?? src,
        );
    final normalized = normalizeUrl(src);
    if (normalized == null || normalized.isEmpty) return fallback;
    if (_isDeprecatedCourseThumbnail(normalized)) return fallback;
    if (isUsableNetworkUrl(normalized)) return normalized;
    if (isAssetPath(normalized)) return normalized;
    return fallback;
  }

  @override
  Widget build(BuildContext context) {
    final normalized = normalizeUrl(src) ?? '';
    final Widget image;

    if (isUsableNetworkUrl(normalized)) {
      image = Image.network(
        normalized,
        key: ValueKey<String>('net-$normalized'),
        width: width,
        height: height,
        fit: fit,
        matchTextDirection: matchTextDirection,
        errorBuilder: (_, _, _) => _placeholderImage(),
        loadingBuilder: (context, child, progress) {
          if (progress == null) return child;
          return SizedBox(
            width: width,
            height: height,
            child: ColoredBox(
              color: Theme.of(context).dividerColor.withValues(alpha: 0.15),
              child: child,
            ),
          );
        },
      );
    } else if (isAssetPath(normalized)) {
      image = Image.asset(
        normalized,
        key: ValueKey<String>('asset-$normalized'),
        width: width,
        height: height,
        fit: fit,
        matchTextDirection: matchTextDirection,
        errorBuilder: (_, _, _) => _placeholderImage(),
      );
    } else {
      image = _placeholderImage();
    }

    if (borderRadius == null) return image;
    return ClipRRect(borderRadius: borderRadius!, child: image);
  }

  Widget _placeholderImage() {
    return Image.asset(
      _resolvedPlaceholder,
      width: width,
      height: height,
      fit: fit,
      matchTextDirection: matchTextDirection,
    );
  }
}
