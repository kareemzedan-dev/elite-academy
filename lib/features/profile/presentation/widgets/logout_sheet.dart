import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:elite_academy/core/navigation/app_routes.dart';
import 'package:elite_academy/core/utils/assets_manager.dart';
import 'package:elite_academy/features/authentication/domain/usecases/logout_usecase.dart';
import 'package:elite_academy/features/authentication/presentation/cubits/session_cubit.dart';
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
          final logout = context.read<LogoutUseCase>();
          await logout();
          if (!context.mounted) return;
          context.read<SessionCubit>().clear();
          Navigator.of(context).pop();
          Navigator.of(context).pushNamedAndRemoveUntil(
            AppRoutes.login,
            (_) => false,
          );
        },
      ),
    );
  }
}
