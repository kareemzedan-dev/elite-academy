import 'dart:io';

import 'package:flutter/material.dart';
import 'package:elite_academy/core/extensions/theme_extension.dart';
import 'package:elite_academy/core/theme/colors_manager.dart';
import 'package:elite_academy/core/theme/styles_manager.dart';
import 'package:elite_academy/core/utils/app_sizes.dart';
import 'package:elite_academy/core/widgets/app_remote_image.dart';

/// Circular user avatar: network image when available, otherwise name initial.
///
/// Never falls back to a static profile asset photo.
class UserAvatar extends StatelessWidget {
  const UserAvatar({
    super.key,
    required this.name,
    this.imageUrl,
    this.localFilePath,
    this.size,
    this.backgroundColor,
    this.foregroundColor,
  });

  final String name;
  final String? imageUrl;
  final String? localFilePath;
  final double? size;
  final Color? backgroundColor;
  final Color? foregroundColor;

  /// First character of [name] (supports Arabic / Latin).
  static String initialOf(String? name) {
    final trimmed = name?.trim() ?? '';
    if (trimmed.isEmpty) return '?';
    final first = String.fromCharCode(trimmed.runes.first);
    // Latin letters get uppercased; Arabic/other scripts stay as-is.
    return first.toUpperCase();
  }

  @override
  Widget build(BuildContext context) {
    final dimension = size ?? AppSizes.w(40);
    final localPath = localFilePath?.trim();
    final hasLocal =
        localPath != null && localPath.isNotEmpty && File(localPath).existsSync();
    final networkUrl = AppRemoteImage.normalizeUrl(imageUrl);
    final hasPhoto = AppRemoteImage.isUsableNetworkUrl(networkUrl);

    return SizedBox(
      width: dimension,
      height: dimension,
      child: ClipOval(
        child: hasLocal
            ? Image.file(
                File(localPath),
                width: dimension,
                height: dimension,
                fit: BoxFit.cover,
                matchTextDirection: false,
                errorBuilder: (_, _, _) => _InitialAvatar(
                  name: name,
                  size: dimension,
                  backgroundColor: backgroundColor,
                  foregroundColor: foregroundColor,
                ),
              )
            : hasPhoto
                ? Image.network(
                    networkUrl!,
                    key: ValueKey<String>(networkUrl),
                    width: dimension,
                    height: dimension,
                    fit: BoxFit.cover,
                    matchTextDirection: false,
                    errorBuilder: (_, _, _) => _InitialAvatar(
                      name: name,
                      size: dimension,
                      backgroundColor: backgroundColor,
                      foregroundColor: foregroundColor,
                    ),
                    loadingBuilder: (context, child, progress) {
                      if (progress == null) return child;
                      return _InitialAvatar(
                        name: name,
                        size: dimension,
                        backgroundColor: backgroundColor,
                        foregroundColor: foregroundColor,
                      );
                    },
                  )
                : _InitialAvatar(
                    name: name,
                    size: dimension,
                    backgroundColor: backgroundColor,
                    foregroundColor: foregroundColor,
                  ),
      ),
    );
  }
}

class _InitialAvatar extends StatelessWidget {
  const _InitialAvatar({
    required this.name,
    required this.size,
    this.backgroundColor,
    this.foregroundColor,
  });

  final String name;
  final double size;
  final Color? backgroundColor;
  final Color? foregroundColor;

  @override
  Widget build(BuildContext context) {
    final colors = context.appColors;
    final bg = backgroundColor ??
        (context.isDarkMode
            ? colors.tileSelectedBackground
            : ColorsManager.otpActiveFill);
    final fg = foregroundColor ??
        (context.isDarkMode ? colors.onSurface : ColorsManager.primary);

    return ColoredBox(
      color: bg,
      child: Center(
        child: Text(
          UserAvatar.initialOf(name),
          textAlign: TextAlign.center,
          style: StylesManager.languageLabel(fg).copyWith(
            fontSize: size * 0.42,
            fontWeight: FontWeight.w700,
            height: 1,
          ),
        ),
      ),
    );
  }
}
