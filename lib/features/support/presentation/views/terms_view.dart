import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:elite_academy/core/error/failure_message.dart';
import 'package:elite_academy/core/utils/app_sizes.dart';
import 'package:elite_academy/core/utils/assets_manager.dart';
import 'package:elite_academy/core/widgets/app_pull_refresh.dart';
import 'package:elite_academy/core/widgets/shimmer/shimmer_skeletons.dart';
import 'package:elite_academy/features/support/domain/usecases/get_static_page_usecase.dart';
import 'package:elite_academy/features/support/presentation/cubits/static_page_cubit.dart';
import 'package:elite_academy/features/support/presentation/views/legal_document_view.dart';

class TermsView extends StatelessWidget {
  const TermsView({super.key});

  static const String routeName = '/terms';

  @override
  Widget build(BuildContext context) {
    return BlocProvider(
      create: (_) => StaticPageCubit(
        getStaticPageUseCase: context.read<GetStaticPageUseCase>(),
        slug: 'terms',
      )..load(),
      child: const StaticLegalPageBody(
        titleKey: 'terms_and_conditions',
        bannerTextKey: 'terms_banner',
        bannerAsset: AssetsManager.termsIllustration,
        introKey: 'terms_intro',
      ),
    );
  }
}

class StaticLegalPageBody extends StatelessWidget {
  const StaticLegalPageBody({
    super.key,
    required this.titleKey,
    required this.bannerTextKey,
    required this.bannerAsset,
    this.introKey,
  });

  final String titleKey;
  final String bannerTextKey;
  final String bannerAsset;
  final String? introKey;

  @override
  Widget build(BuildContext context) {
    return BlocBuilder<StaticPageCubit, StaticPageState>(
      builder: (context, state) {
        if (state.isLoading || state.status == StaticPageStatus.initial) {
          return LegalDocumentShimmer(title: titleKey.tr());
        }
        if (state.hasError) {
          return Scaffold(
            body: AppPullRefresh.fill(
              onRefresh: context.read<StaticPageCubit>().refresh,
              child: Center(
                child: Padding(
                  padding: EdgeInsets.all(AppSizes.p24),
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Text(
                        failureMessage(state.failure!),
                        textAlign: TextAlign.center,
                      ),
                      SizedBox(height: AppSizes.h12),
                      TextButton(
                        onPressed: () => context.read<StaticPageCubit>().load(),
                        child: const Text('Retry'),
                      ),
                    ],
                  ),
                ),
              ),
            ),
          );
        }

        return LegalDocumentView(
          titleKey: titleKey,
          bannerTextKey: bannerTextKey,
          bannerAsset: bannerAsset,
          introKey: introKey,
          content: state.page?.content ?? '',
          onRefresh: context.read<StaticPageCubit>().refresh,
        );
      },
    );
  }
}
