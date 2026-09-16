import 'dart:io';

import 'package:dio/dio.dart';
import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:path/path.dart' as p;
import 'package:path_provider/path_provider.dart';
import 'package:share_plus/share_plus.dart';
import 'package:elite_academy/core/network/token_storage.dart';
import 'package:elite_academy/core/widgets/app_error_sheet.dart';
import 'package:elite_academy/core/widgets/app_remote_image.dart';
import 'package:elite_academy/core/widgets/in_app_attachment_open.dart';

/// Eye opens in-app. Download saves to the device without opening a viewer.
class RemoteFileActions {
  RemoteFileActions._();

  static String? resolveUrl(String? raw) {
    final normalized = AppRemoteImage.normalizeUrl(raw);
    if (!AppRemoteImage.isUsableNetworkUrl(normalized)) return null;
    return normalized;
  }

  static bool isImagePath(String? value) {
    return InAppAttachmentOpen.kindOf(fileName: value, url: value) ==
        InAppAttachmentKind.image;
  }

  static Future<bool> download(
    BuildContext context, {
    required String? rawUrl,
    required String fileName,
    String? localPath,
  }) async {
    final hasLocal =
        localPath != null &&
        localPath.trim().isNotEmpty &&
        File(localPath).existsSync();
    final url = resolveUrl(rawUrl);
    if (!hasLocal && url == null) {
      _showError(context);
      return false;
    }

    final token = _token(context);
    _showSaving(context);
    try {
      final dest = await _uniqueDestFile(
        _safeFileName(fileName, fallbackUrl: url ?? rawUrl),
      );
      if (hasLocal) {
        await File(localPath).copy(dest.path);
      } else {
        await _downloadRemote(url: url!, destPath: dest.path, token: token);
      }
      if (!context.mounted) return true;
      Navigator.of(context, rootNavigator: true).pop();
      _showSaved(context, p.basename(dest.path));
      return true;
    } catch (_) {
      if (!context.mounted) return false;
      Navigator.of(context, rootNavigator: true).pop();
      _showError(context);
      return false;
    }
  }

  static Future<bool> share(
    BuildContext context, {
    required String? rawUrl,
    required String fileName,
    String? text,
  }) async {
    final url = resolveUrl(rawUrl);
    if (url == null) {
      _showError(context);
      return false;
    }

    final token = _token(context);
    _showSaving(context);
    try {
      final dir = await getTemporaryDirectory();
      final dest = File(
        p.join(dir.path, _safeFileName(fileName, fallbackUrl: url)),
      );
      await _downloadRemote(url: url, destPath: dest.path, token: token);
      if (!context.mounted) return true;
      Navigator.of(context, rootNavigator: true).pop();
      await SharePlus.instance.share(
        ShareParams(
          files: [XFile(dest.path, mimeType: 'application/pdf')],
          text: text,
          subject: fileName,
        ),
      );
      return true;
    } catch (_) {
      if (!context.mounted) return false;
      Navigator.of(context, rootNavigator: true).pop();
      _showError(context);
      return false;
    }
  }

  static Future<void> preview(
    BuildContext context, {
    required String? rawUrl,
    required String fileName,
    String? localPath,
  }) async {
    final hasLocal = localPath != null && localPath.trim().isNotEmpty;
    final url = resolveUrl(rawUrl);
    if (!hasLocal && url == null) {
      _showError(context);
      return;
    }

    if (!context.mounted) return;
    await InAppAttachmentOpen.open(
      context,
      rawUrl: url ?? rawUrl,
      fileName: fileName,
      localPath: localPath,
    );
  }

  static String? _token(BuildContext context) {
    try {
      final token = context.read<TokenStorage>().token;
      if (token == null || token.isEmpty) return null;
      return token;
    } catch (_) {
      return null;
    }
  }

  static Future<void> _downloadRemote({
    required String url,
    required String destPath,
    required String? token,
  }) async {
    final dio = Dio(
      BaseOptions(
        connectTimeout: const Duration(seconds: 30),
        receiveTimeout: const Duration(seconds: 90),
        followRedirects: true,
      ),
    );
    await dio.download(
      url,
      destPath,
      options: Options(
        headers: token == null ? null : {'Authorization': 'Bearer $token'},
      ),
    );
  }

  static Future<File> _uniqueDestFile(String fileName) async {
    final dir = await _downloadsDirectory();
    await dir.create(recursive: true);
    var candidate = File(p.join(dir.path, fileName));
    if (!await candidate.exists()) return candidate;

    final ext = p.extension(fileName);
    final stem = p.basenameWithoutExtension(fileName);
    var index = 1;
    while (await candidate.exists()) {
      candidate = File(p.join(dir.path, '$stem ($index)$ext'));
      index += 1;
    }
    return candidate;
  }

  static Future<Directory> _downloadsDirectory() async {
    if (Platform.isAndroid) {
      final public = Directory('/storage/emulated/0/Download');
      if (await public.exists()) {
        try {
          final probe = File(p.join(public.path, '.elite_academy_write_probe'));
          await probe.writeAsString('ok');
          await probe.delete();
          return public;
        } catch (_) {}
      }
      final external = await getExternalStorageDirectory();
      if (external != null) {
        return Directory(p.join(external.path, 'Download'));
      }
    }
    final docs = await getApplicationDocumentsDirectory();
    return Directory(p.join(docs.path, 'Downloads'));
  }

  static String _safeFileName(String raw, {String? fallbackUrl}) {
    var name = raw.trim();
    if (name.isEmpty || name == '.' || name == '..') {
      name = 'file';
    }
    name = name.replaceAll(RegExp(r'[\\/:*?"<>|]'), '_');
    if (p.extension(name).isEmpty) {
      final fromUrl = p.extension(Uri.tryParse(fallbackUrl ?? '')?.path ?? '');
      if (fromUrl.isNotEmpty) name = '$name$fromUrl';
    }
    return name;
  }

  static void _showSaving(BuildContext context) {
    showDialog<void>(
      context: context,
      barrierDismissible: false,
      builder: (_) => const Center(child: CircularProgressIndicator()),
    );
  }

  static void _showSaved(BuildContext context, String fileName) {
    final messenger = ScaffoldMessenger.maybeOf(context);
    final message = 'file_download_success'.tr(args: [fileName]);
    if (messenger == null) return;
    messenger
      ..hideCurrentSnackBar()
      ..showSnackBar(SnackBar(content: Text(message)));
  }

  static void _showError(BuildContext context) {
    showErrorPopup(context, 'error_file_unavailable');
  }
}
