import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:elite_academy/core/extensions/theme_extension.dart';
import 'package:elite_academy/core/theme/colors_manager.dart';
import 'package:elite_academy/core/theme/styles_manager.dart';
import 'package:elite_academy/core/utils/app_sizes.dart';
import 'package:elite_academy/core/utils/assets_manager.dart';
import 'package:elite_academy/core/utils/remote_file_actions.dart';
import 'package:elite_academy/core/widgets/feature_sheet_scaffold.dart';
import 'package:elite_academy/core/widgets/primary_button.dart';
import 'package:elite_academy/features/checkout/presentation/widgets/order_confirmation_sheet.dart';
import 'package:elite_academy/features/orders/domain/entities/order_item.dart';
import 'package:elite_academy/features/orders/domain/usecases/create_free_edit_request_usecase.dart';
import 'package:elite_academy/features/orders/presentation/cubits/free_edit_request_cubit.dart';
import 'package:elite_academy/features/orders/presentation/widgets/order_details_sections.dart';
import 'package:elite_academy/features/services/presentation/widgets/service_shared_widgets.dart';

class FreeEditRequestView extends StatelessWidget {
  const FreeEditRequestView({super.key, required this.order});

  final OrderItem order;

  @override
  Widget build(BuildContext context) {
    return BlocProvider(
      create: (_) => FreeEditRequestCubit(
        createFreeEditRequestUseCase:
            context.read<CreateFreeEditRequestUseCase>(),
        orderId: order.id,
        freeEditsRemaining: order.freeEditsRemaining ?? 5,
      ),
      child: _FreeEditRequestBody(order: order),
    );
  }
}

class _FreeEditRequestBody extends StatelessWidget {
  const _FreeEditRequestBody({required this.order});

  final OrderItem order;

  Future<void> _submit(BuildContext context) async {
    final cubit = context.read<FreeEditRequestCubit>();
    final ok = await cubit.submit();
    if (!ok || !context.mounted) return;

    await OrderConfirmationSheet.show(
      context,
      titleKey: 'order_confirmation_title',
      bodyKey: 'order_confirmation_body',
      onGoToOrders: () {
        Navigator.of(context).popUntil((route) => route.isFirst);
      },
      onContinueBrowsing: () {
        Navigator.of(context).popUntil((route) => route.isFirst);
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    final colors = context.appColors;
    final cubit = context.watch<FreeEditRequestCubit>();
    final state = cubit.state;
    final delivery = order.deliveryAttachment ??
        order.attachment ??
        const OrderAttachment(name: 'file.docx', sizeLabel: '2.4 MB');

    return FeatureSheetScaffold(
      title: context.tr('orders_free_edit_title'),
      backStyle: FeatureBackStyle.navy,
      footer: SafeArea(
        top: false,
        child: Padding(
          padding: EdgeInsetsDirectional.fromSTEB(
            AppSizes.p16,
            AppSizes.h8,
            AppSizes.p16,
            AppSizes.h12,
          ),
          child: PrimaryButton(
            label: context.tr('orders_free_edit_submit'),
            isLoading: state.submitting,
            onPressed: state.canSubmit ? () => _submit(context) : null,
          ),
        ),
      ),
      body: ListView(
        padding: EdgeInsetsDirectional.only(
          start: AppSizes.p16,
          end: AppSizes.p16,
          top: AppSizes.h16,
          bottom: AppSizes.h24,
        ),
        children: [
          Container(
            width: double.infinity,
            padding: EdgeInsets.all(AppSizes.p16),
            decoration: BoxDecoration(
              color: context.isDarkMode
                  ? colors.surface
                  : ColorsManager.white,
              borderRadius: BorderRadius.circular(AppSizes.r20),
              boxShadow: [
                BoxShadow(
                  color: ColorsManager.black.withValues(alpha: 0.05),
                  blurRadius: AppSizes.w(12),
                  offset: Offset(0, AppSizes.h(3)),
                ),
              ],
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                ServiceFormSectionHeader(
                  labelKey: 'orders_delivery_file',
                  iconAsset: AssetsManager.documentIcon,
                ),
                SizedBox(height: AppSizes.h12),
                OrderFileRow(
                  attachment: delivery,
                  onPreview: delivery.url == null || delivery.url!.isEmpty
                      ? null
                      : () => RemoteFileActions.preview(
                            context,
                            rawUrl: delivery.url,
                            fileName: delivery.name,
                          ),
                  onDownload: delivery.url == null || delivery.url!.isEmpty
                      ? null
                      : () async {
                          final ok =
                              await RemoteFileActions.download(delivery.url);
                          if (!ok && context.mounted) {
                            ScaffoldMessenger.of(context).showSnackBar(
                              SnackBar(
                                content: Text('error_file_unavailable'.tr()),
                              ),
                            );
                          }
                        },
                ),
                SizedBox(height: AppSizes.h16),
                Text(
                  context.tr(
                    'orders_free_edit_available',
                    args: ['${state.freeEditsRemaining}'],
                  ),
                  textAlign: TextAlign.start,
                  style: StylesManager.subtitleRegular(
                    ColorsManager.otpActiveBorder,
                  ).copyWith(
                    fontSize: AppSizes.sp13,
                    fontWeight: FontWeight.w600,
                    height: 1.45,
                  ),
                ),
                SizedBox(height: AppSizes.h20),
                ServiceFormSectionHeader(
                  labelKey: 'orders_free_edit_description_label',
                  iconAsset: AssetsManager.documentIcon,
                  iconSize: AppSizes.sp22,
                ),
                SizedBox(height: AppSizes.h12),
                TextField(
                  minLines: 5,
                  maxLines: 8,
                  onChanged: cubit.updateDescription,
                  textAlign: TextAlign.start,
                  style: StylesManager.subtitleRegular(colors.onSurface)
                      .copyWith(fontSize: AppSizes.sp13, height: 1.45),
                  decoration: InputDecoration(
                    hintText: context.tr('orders_free_edit_description_hint'),
                    hintStyle: StylesManager.subtitleRegular(colors.subtitle)
                        .copyWith(fontSize: AppSizes.sp13),
                    filled: true,
                    fillColor: context.isDarkMode
                        ? ColorsManager.fieldFillDark
                        : ColorsManager.fieldFill,
                    contentPadding: EdgeInsets.all(AppSizes.p14),
                    border: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(AppSizes.r16),
                      borderSide: BorderSide(color: colors.tileBorder),
                    ),
                    enabledBorder: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(AppSizes.r16),
                      borderSide: BorderSide(color: colors.tileBorder),
                    ),
                    focusedBorder: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(AppSizes.r16),
                      borderSide: const BorderSide(
                        color: ColorsManager.otpActiveBorder,
                      ),
                    ),
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
