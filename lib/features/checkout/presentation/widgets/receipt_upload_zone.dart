import 'dart:io';

import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';
import 'package:image_picker/image_picker.dart';
import 'package:elite_academy/core/theme/colors_manager.dart';
import 'package:elite_academy/core/theme/styles_manager.dart';
import 'package:elite_academy/core/utils/app_sizes.dart';
import 'package:elite_academy/core/widgets/app_upload_zone.dart';

class ReceiptUploadZone extends StatelessWidget {
  const ReceiptUploadZone({
    super.key,
    required this.receipt,
    required this.onTap,
  });

  final XFile? receipt;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return AppUploadZone(
      onTap: onTap,
      hintTitleKey: 'upload_receipt_hint_title',
      hintActionKey: 'upload_receipt_hint_action',
      formatsKey: 'upload_receipt_hint_formats',
      preview: receipt == null
          ? null
          : _Preview(path: receipt!.path, onChange: onTap),
    );
  }
}

class _Preview extends StatelessWidget {
  const _Preview({required this.path, required this.onChange});

  final String path;
  final VoidCallback onChange;

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        ClipRRect(
          borderRadius: BorderRadius.circular(AppSizes.r12),
          child: Image.file(
            File(path),
            height: AppSizes.h(160),
            width: double.infinity,
            fit: BoxFit.cover,
            matchTextDirection: false,
          ),
        ),
        SizedBox(height: AppSizes.h12),
        TextButton(
          onPressed: onChange,
          child: Text(
            context.tr('upload_receipt_change'),
            style: StylesManager.languageLabel(ColorsManager.primary).copyWith(
              fontSize: AppSizes.sp13,
              fontWeight: FontWeight.w700,
            ),
          ),
        ),
      ],
    );
  }
}
