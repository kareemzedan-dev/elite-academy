import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:elite_academy/core/error/failure_message.dart';
import 'package:elite_academy/core/extensions/theme_extension.dart';
import 'package:elite_academy/core/theme/colors_manager.dart';
import 'package:elite_academy/core/theme/styles_manager.dart';
import 'package:elite_academy/core/utils/app_sizes.dart';
import 'package:elite_academy/core/widgets/app_pull_refresh.dart';
import 'package:elite_academy/core/widgets/shimmer/shimmer_skeletons.dart';
import 'package:elite_academy/features/home/presentation/widgets/home_header.dart';
import 'package:elite_academy/features/services/domain/usecases/get_services_usecase.dart';
import 'package:elite_academy/features/services/presentation/cubits/services_cubit.dart';
import 'package:elite_academy/features/services/presentation/views/service_details_view.dart';
import 'package:elite_academy/features/services/presentation/widgets/service_card.dart';

class ServicesView extends StatelessWidget {
  const ServicesView({super.key});

  @override
  Widget build(BuildContext context) {
    return BlocProvider(
      create: (_) => ServicesCubit(
        getServicesUseCase: context.read<GetServicesUseCase>(),
      )..load(),
      child: const _ServicesBody(),
    );
  }
}

class _ServicesBody extends StatelessWidget {
  const _ServicesBody();

  @override
  Widget build(BuildContext context) {
    AppSizes.init(context);
    final colors = context.appColors;
    final state = context.watch<ServicesCubit>().state;
    final width = MediaQuery.sizeOf(context).width;
    final crossAxisCount = width >= 900 ? 3 : 2;

    return ColoredBox(
      color: ColorsManager.primary,
      child: Column(
        children: [
          SafeArea(
            bottom: false,
            child: HomeHeader(
              supportBadge: state.supportBadge,
              notificationBadge: state.notificationBadge,
            ),
          ),
          Expanded(
            child: Container(
              width: double.infinity,
              decoration: BoxDecoration(
                color: context.isDarkMode
                    ? colors.sheet
                    : ColorsManager.background,
                borderRadius: BorderRadius.vertical(
                  top: Radius.circular(AppSizes.r32),
                ),
              ),
              clipBehavior: Clip.antiAlias,
              child: state.isLoading
                  ? const ServicesGridShimmer()
                  : state.hasError
                      ? AppPullRefresh.fill(
                          onRefresh: () =>
                              context.read<ServicesCubit>().refresh(),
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
                                  onPressed: () =>
                                      context.read<ServicesCubit>().load(),
                                  child: const Text('Retry'),
                                ),
                              ],
                            ),
                          ),
                          ),
                        )
                      : state.isEmpty
                          ? AppPullRefresh.fill(
                              onRefresh: () =>
                                  context.read<ServicesCubit>().refresh(),
                              child: Center(
                              child: Text(
                                context.tr('orders_empty_title'),
                                style: StylesManager.subtitleRegular(
                                  colors.subtitle,
                                ),
                              ),
                              ),
                            )
                          : AppPullRefresh(
                              onRefresh: () =>
                                  context.read<ServicesCubit>().refresh(),
                              child: CustomScrollView(
                              physics: const AlwaysScrollableScrollPhysics(),
                              slivers: [
                                SliverToBoxAdapter(
                                  child: Padding(
                                    padding: EdgeInsetsDirectional.only(
                                      start: AppSizes.p20,
                                      end: AppSizes.p20,
                                      top: AppSizes.h20,
                                      bottom: AppSizes.h16,
                                    ),
                                    child: Text(
                                      context.tr('services_intro'),
                                      textAlign: TextAlign.start,
                                      style: StylesManager.subtitleRegular(
                                        colors.subtitle,
                                      ).copyWith(
                                        fontSize: AppSizes.sp13,
                                        height: 1.5,
                                      ),
                                    ),
                                  ),
                                ),
                                Builder(
                                  builder: (context) {
                                    debugPrint(
                                      '[ServicesDebug] UI rendered services '
                                      'count=${state.services.length}',
                                    );
                                    for (final s in state.services) {
                                      debugPrint(
                                        '[ServicesDebug] UI render '
                                        'id=${s.id} title="${s.titleKey}"',
                                      );
                                    }
                                    return SliverPadding(
                                      padding: EdgeInsetsDirectional.only(
                                        start: AppSizes.p16,
                                        end: AppSizes.p16,
                                        bottom: AppSizes.h24,
                                      ),
                                      sliver: SliverList(
                                        delegate: SliverChildBuilderDelegate(
                                          (context, rowIndex) {
                                            final start =
                                                rowIndex * crossAxisCount;
                                            if (start >=
                                                state.services.length) {
                                              return null;
                                            }

                                            final end =
                                                (start + crossAxisCount).clamp(
                                              0,
                                              state.services.length,
                                            );
                                            final rowItems = state.services
                                                .sublist(start, end);

                                            return Padding(
                                              padding: EdgeInsets.only(
                                                bottom: AppSizes.h12,
                                              ),
                                              child: IntrinsicHeight(
                                                child: Row(
                                                  crossAxisAlignment:
                                                      CrossAxisAlignment
                                                          .stretch,
                                                  children: [
                                                    for (var i = 0;
                                                        i < crossAxisCount;
                                                        i++) ...[
                                                      if (i > 0)
                                                        SizedBox(
                                                          width: AppSizes.p12,
                                                        ),
                                                      Expanded(
                                                        child: i <
                                                                rowItems.length
                                                            ? ServiceCard(
                                                                service:
                                                                    rowItems[i],
                                                                onTap: () {
                                                                  Navigator.of(
                                                                    context,
                                                                  ).push(
                                                                    MaterialPageRoute<
                                                                        void>(
                                                                      builder: (_) =>
                                                                          ServiceDetailsView(
                                                                        service:
                                                                            rowItems[i],
                                                                      ),
                                                                    ),
                                                                  );
                                                                },
                                                              )
                                                            : const SizedBox
                                                                .shrink(),
                                                      ),
                                                    ],
                                                  ],
                                                ),
                                              ),
                                            );
                                          },
                                          childCount: (state.services.length /
                                                  crossAxisCount)
                                              .ceil(),
                                        ),
                                      ),
                                    );
                                  },
                                ),
                              ],
                            ),
                            ),
            ),
          ),
        ],
      ),
    );
  }
}
