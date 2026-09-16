import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:elite_academy/core/auth/auth_session_cleanup.dart';
import 'package:elite_academy/core/utils/assets_manager.dart';
import 'package:elite_academy/features/profile/presentation/widgets/profile_confirm_sheet.dart';
class LogoutSheet {
  LogoutSheet._();

  static Future<void> show(BuildContext context) {
    return ProfileConfirmSheet.show(
      context,
      sheet: ProfileConfirmSheet(
        illustrationAsset: AssetsManager.logoutIllustration,
        titleKey: 'profile_logout',
        subtitleKey: 'profile_logout_confirm',
        primaryLabelKey: 'profile_go_back',
        secondaryLabelKey: 'profile_logout',
        onPrimary: () => Navigator.of(context).pop(),
        onSecondary: () async {
          final cleanup = context.read<AuthSessionCleanup>();
          Navigator.of(context).pop();
          await cleanup.signOut();
        },
      ),
    );
  }
}
