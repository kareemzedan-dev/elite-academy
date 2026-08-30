import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:elite_academy/core/utils/assets_manager.dart';
import 'package:elite_academy/features/support/domain/usecases/get_static_page_usecase.dart';
import 'package:elite_academy/features/support/presentation/cubits/static_page_cubit.dart';
import 'package:elite_academy/features/support/presentation/views/terms_view.dart';

class PrivacyView extends StatelessWidget {
  const PrivacyView({super.key});

  static const String routeName = '/privacy';

  @override
  Widget build(BuildContext context) {
    return BlocProvider(
      create: (_) => StaticPageCubit(
        getStaticPageUseCase: context.read<GetStaticPageUseCase>(),
        slug: 'privacy',
      )..load(),
      child: const StaticLegalPageBody(
        titleKey: 'privacy_title',
        bannerTextKey: 'privacy_banner',
        bannerAsset: AssetsManager.privacyIllustration,
      ),
    );
  }
}
