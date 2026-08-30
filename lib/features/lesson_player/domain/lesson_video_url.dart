import 'package:elite_academy/core/network/api_constants.dart';
import 'package:elite_academy/core/widgets/app_remote_image.dart';

/// Resolves lesson-by-id `videoUrl` into an absolute http(s) URL for
/// [VideoPlayerController.networkUrl], or null when unusable.
String? resolveLessonVideoUrl(String? raw) {
  final value = raw?.trim() ?? '';
  if (value.isEmpty || value.toLowerCase() == 'null') return null;

  final normalized = AppRemoteImage.normalizeUrl(value) ?? value;
  if (AppRemoteImage.isUsableNetworkUrl(normalized)) {
    return AppRemoteImage.normalizeUrl(normalized) ?? normalized;
  }

  // Relative path without a leading slash (e.g. `uploads/lessons/a.mp4`).
  if (!normalized.contains('://')) {
    final base = ApiConstants.baseUrl.replaceAll(RegExp(r'/$'), '');
    final path = normalized.startsWith('/') ? normalized : '/$normalized';
    final candidate = '$base$path';
    if (AppRemoteImage.isUsableNetworkUrl(candidate)) return candidate;
  }

  return null;
}
