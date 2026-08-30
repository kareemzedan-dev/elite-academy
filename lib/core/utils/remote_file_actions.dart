import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';
import 'package:url_launcher/url_launcher.dart';
import 'package:elite_academy/core/theme/colors_manager.dart';
import 'package:elite_academy/core/utils/app_sizes.dart';
import 'package:elite_academy/core/widgets/app_remote_image.dart';

/// Opens / previews remote files (order attachments, lesson files, etc.).
class RemoteFileActions {
  RemoteFileActions._();

  static String? resolveUrl(String? raw) {
    final normalized = AppRemoteImage.normalizeUrl(raw);
    if (!AppRemoteImage.isUsableNetworkUrl(normalized)) return null;
    return normalized;
  }

  static bool isImagePath(String? value) {
    final v = (value ?? '').toLowerCase().split('?').first;
    return v.endsWith('.png') ||
        v.endsWith('.jpg') ||
        v.endsWith('.jpeg') ||
        v.endsWith('.gif') ||
        v.endsWith('.webp') ||
        v.endsWith('.bmp');
  }

  static Future<bool> download(String? rawUrl) async {
    final url = resolveUrl(rawUrl);
    if (url == null) return false;
    final uri = Uri.tryParse(url);
    if (uri == null) return false;
    return launchUrl(uri, mode: LaunchMode.externalApplication);
  }

  static Future<void> preview(
    BuildContext context, {
    required String? rawUrl,
    required String fileName,
  }) async {
    final url = resolveUrl(rawUrl);
    if (url == null) {
      _showError(context);
      return;
    }

    if (isImagePath(fileName) || isImagePath(url)) {
      if (!context.mounted) return;
      await showDialog<void>(
        context: context,
        builder: (dialogContext) {
          return Dialog(
            insetPadding: EdgeInsets.all(AppSizes.p16),
            backgroundColor: ColorsManager.black,
            child: Stack(
              children: [
                InteractiveViewer(
                  child: AspectRatio(
                    aspectRatio: 1,
                    child: Image.network(
                      url,
                      fit: BoxFit.contain,
                      matchTextDirection: false,
                      errorBuilder: (_, _, _) => const Center(
                        child: Icon(
                          Icons.broken_image_outlined,
                          color: ColorsManager.white,
                          size: 48,
                        ),
                      ),
                    ),
                  ),
                ),
                PositionedDirectional(
                  top: AppSizes.p8,
                  end: AppSizes.p8,
                  child: IconButton(
                    onPressed: () => Navigator.of(dialogContext).pop(),
                    icon: const Icon(Icons.close, color: ColorsManager.white),
                  ),
                ),
              ],
            ),
          );
        },
      );
      return;
    }

    final opened = await download(url);
    if (!opened && context.mounted) _showError(context);
  }

  static void _showError(BuildContext context) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(content: Text('error_file_unavailable'.tr())),
    );
  }
}
