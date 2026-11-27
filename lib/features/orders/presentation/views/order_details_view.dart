import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';
import 'package:elite_academy/core/extensions/theme_extension.dart';
import 'package:elite_academy/core/theme/colors_manager.dart';
import 'package:elite_academy/core/theme/styles_manager.dart';
import 'package:elite_academy/core/utils/app_sizes.dart';
import 'package:elite_academy/core/utils/assets_manager.dart';
import 'package:elite_academy/core/utils/remote_file_actions.dart';
import 'package:elite_academy/core/widgets/app_asset_icon.dart';
import 'package:elite_academy/core/widgets/feature_sheet_scaffold.dart';
import 'package:elite_academy/core/widgets/primary_button.dart';
import 'package:elite_academy/core/widgets/secondary_button.dart';
import 'package:elite_academy/features/chat/domain/entities/chat_thread_target.dart';
import 'package:elite_academy/features/chat/presentation/chat_navigator.dart';
import 'package:elite_academy/features/checkout/domain/entities/order_summary_data.dart';
import 'package:elite_academy/features/checkout/presentation/views/order_summary_view.dart';
import 'package:elite_academy/features/orders/domain/entities/order_item.dart';
import 'package:elite_academy/features/orders/presentation/views/free_edit_request_view.dart';
import 'package:elite_academy/features/orders/presentation/widgets/order_chips.dart';
import 'package:elite_academy/features/orders/presentation/widgets/order_details_sections.dart';
import 'package:elite_academy/features/orders/presentation/widgets/order_reject_offer_sheet.dart';

class OrderDetailsView extends StatelessWidget {
  const OrderDetailsView({super.key, required this.order});

  final OrderItem order;

  void _acceptAndPay(BuildContext context) {
    _openPayment(context);
  }

  void _openPayment(BuildContext context) {
    Navigator.of(context).push(
      MaterialPageRoute<void>(
        builder: (_) => OrderSummaryView(
          data: OrderSummaryData(
            titleKey: order.titleKey,
            imageAsset: order.imageAsset,
            price: order.totalPrice ?? '0.00',
            rating: 0,
            maxRating: 5,
            lecturesCount: 0,
            hoursCount: 0,
            payment: OrderSummaryData.pendingPayment,
            isService: order.kind == OrderKind.service,
            priceLabelKey: order.kind == OrderKind.service
                ? 'order_summary_service_price'
                : 'order_summary_course_price',
            orderId: order.id,
            courseId: order.courseId,
          ),
        ),
      ),
    );
  }

  Future<void> _rejectOffer(BuildContext context) async {
    final confirmed = await OrderRejectOfferSheet.show(context);
    if (confirmed == true && context.mounted) {
      Navigator.of(context).maybePop();
    }
  }

  void _openServiceChat(BuildContext context) {
    ChatNavigator.openThread(
      context,
      target: ChatThreadTarget(
        type: ChatConversationType.service,
        orderId: order.id,
        title: order.titleKey,
      ),
    );
  }

  void _openFreeEdit(BuildContext context) {
    Navigator.of(context).push(
      MaterialPageRoute<void>(
        builder: (_) => FreeEditRequestView(order: order),
      ),
    );
  }

  Future<void> _previewAttachment(
    BuildContext context,
    OrderAttachment attachment,
  ) {
    return RemoteFileActions.preview(
      context,
      rawUrl: attachment.url,
      fileName: attachment.name,
    );
  }

  Future<void> _downloadAttachment(
    BuildContext context,
    OrderAttachment attachment,
  ) {
    return RemoteFileActions.download(
      context,
      rawUrl: attachment.url,
      fileName: attachment.name,
    );
  }

  @override
  Widget build(BuildContext context) {
    final attachmentTitle = order.status == OrderStatus.waitingQuote ||
            order.status == OrderStatus.priceOffer
        ? 'orders_reference_content'
        : 'orders_thesis_file';

    return FeatureSheetScaffold(
      title: context.tr('orders_details_title'),
      backStyle: FeatureBackStyle.navy,
      footer: _buildFooter(context),
      body: ListView(
        padding: EdgeInsetsDirectional.only(
          start: AppSizes.p16,
          end: AppSizes.p16,
          top: AppSizes.h16,
          bottom: AppSizes.h24,
        ),
        children: [
          Row(
            children: [
              OrderDateChip(date: order.date),
              const Spacer(),
              OrderStatusBadge(status: order.status),
            ],
          ),
          SizedBox(height: AppSizes.h16),
          OrderServiceSummaryCard(
            titleKey: order.titleKey,
            imageAsset: order.imageAsset,
          ),
          if (order.kind == OrderKind.service) ...[
            SizedBox(height: AppSizes.h14),
            Material(
              color: context.isDarkMode
                  ? context.appColors.surface
                  : const Color(0xFFF5F5F5),
              borderRadius: BorderRadius.circular(AppSizes.r16),
              child: InkWell(
                onTap: () => _openServiceChat(context),
                borderRadius: BorderRadius.circular(AppSizes.r16),
                child: Padding(
                  padding: EdgeInsets.all(AppSizes.p12),
                  child: Row(
                    children: [
                      Icon(
                        Icons.chat_bubble_outline_rounded,
                        size: AppSizes.sp18,
                        color: ColorsManager.primary,
                      ),
                      SizedBox(width: AppSizes.p10),
                      Expanded(
                        child: Text(
                          context.tr('orders_start_chat'),
                          style: StylesManager.languageLabel(
                            context.appColors.onSurface,
                          ).copyWith(fontSize: AppSizes.sp14),
                        ),
                      ),
                      Icon(
                        Icons.chevron_left,
                        color: context.appColors.subtitle,
                      ),
                    ],
                  ),
                ),
              ),
            ),
          ],
          if (order.infoNoteKey != null) ...[
            SizedBox(height: AppSizes.h14),
            OrderInfoBanner(textKey: order.infoNoteKey!),
          ],
          if (order.descriptionKey != null) ...[
            SizedBox(height: AppSizes.h14),
            OrderTextSection(
              titleKey:
                  order.descriptionSectionKey ?? 'service_form_thesis_title_label',
              bodyKey: order.descriptionKey!,
              iconAsset: order.descriptionSectionKey ==
                      'service_form_presentation_label'
                  ? AssetsManager.briefcaseIcon
                  : AssetsManager.documentIcon,
            ),
          ],
          if (order.attachment != null) ...[
            SizedBox(height: AppSizes.h14),
            OrderFileSection(
              titleKey: attachmentTitle,
              attachment: order.attachment!,
              iconAsset: AssetsManager.documentIcon,
              onPreview: () => _previewAttachment(context, order.attachment!),
              onDownload: () => _downloadAttachment(context, order.attachment!),
            ),
          ],
          if (order.deliveryAttachment != null) ...[
            SizedBox(height: AppSizes.h14),
            OrderFileSection(
              titleKey: 'orders_delivery_file',
              attachment: order.deliveryAttachment!,
              iconAsset: AssetsManager.documentIcon,
              onPreview: () =>
                  _previewAttachment(context, order.deliveryAttachment!),
              onDownload: () =>
                  _downloadAttachment(context, order.deliveryAttachment!),
            ),
          ],
          if (order.status == OrderStatus.editing) ...[
            SizedBox(height: AppSizes.h14),
            _EditStatusCard(status: order.status),
          ],
        ],
      ),
    );
  }

  Widget? _buildFooter(BuildContext context) {
    switch (order.status) {
      case OrderStatus.priceOffer:
        return _PriceOfferFooter(
          totalPrice: order.totalPrice ?? '25.00',
          onReject: () => _rejectOffer(context),
          onAccept: () => _acceptAndPay(context),
        );
      case OrderStatus.underReview:
        if (!order.canUploadPaymentReceipt) return null;
        return SafeArea(
          top: false,
          child: Padding(
            padding: EdgeInsetsDirectional.fromSTEB(
              AppSizes.p16,
              AppSizes.h8,
              AppSizes.p16,
              AppSizes.h12,
            ),
            child: PrimaryButton(
              label: context.tr('orders_upload_receipt'),
              height: AppSizes.h40,
              onPressed: () => _openPayment(context),
            ),
          ),
        );
      case OrderStatus.delivered:
        return _DeliveredFooter(
          onFreeEdit: () => _openFreeEdit(context),
          onChat: () => _openServiceChat(context),
        );
      case OrderStatus.editing:
        return SafeArea(
          top: false,
          child: Padding(
            padding: EdgeInsetsDirectional.fromSTEB(
              AppSizes.p16,
              AppSizes.h8,
              AppSizes.p16,
              AppSizes.h12,
            ),
            child: PrimaryButton(
              label: context.tr('orders_free_edit_new_request'),
              height: AppSizes.h40,
              onPressed: () => _openFreeEdit(context),
            ),
          ),
        );
      default:
        return null;
    }
  }
}

class _EditStatusCard extends StatelessWidget {
  const _EditStatusCard({required this.status});

  final OrderStatus status;

  @override
  Widget build(BuildContext context) {
    final colors = context.appColors;
    final isDark = context.isDarkMode;

    return Container(
      width: double.infinity,
      padding: EdgeInsets.all(AppSizes.p14),
      decoration: BoxDecoration(
        color: isDark ? colors.surface : ColorsManager.lightGray,
        borderRadius: BorderRadius.circular(AppSizes.r16),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              AppAssetIcon(
                AssetsManager.documentIcon,
                size: AppSizes.sp18,
                color: ColorsManager.otpActiveBorder,
              ),
              SizedBox(width: AppSizes.p8),
              Text(
                context.tr('orders_edit_number', args: ['1']),
                style: StylesManager.languageLabel(colors.onSurface).copyWith(
                  fontSize: AppSizes.sp14,
                  fontWeight: FontWeight.w700,
                ),
              ),
            ],
          ),
          SizedBox(height: AppSizes.h12),
          OrderStatusBadge(status: status),
        ],
      ),
    );
  }
}

class _PriceOfferFooter extends StatelessWidget {
  const _PriceOfferFooter({
    required this.totalPrice,
    required this.onReject,
    required this.onAccept,
  });

  final String totalPrice;
  final VoidCallback onReject;
  final VoidCallback onAccept;

  @override
  Widget build(BuildContext context) {
    final colors = context.appColors;
    final isDark = context.isDarkMode;

    return Container(
      padding: EdgeInsetsDirectional.only(
        start: AppSizes.p16,
        end: AppSizes.p16,
        top: AppSizes.h14,
        bottom: AppSizes.h12,
      ),
      decoration: BoxDecoration(
        color: isDark ? colors.sheet : ColorsManager.background,
        boxShadow: [
          BoxShadow(
            color: ColorsManager.black.withValues(alpha: 0.06),
            blurRadius: AppSizes.w(14),
            offset: Offset(0, -AppSizes.h(3)),
          ),
        ],
      ),
      child: SafeArea(
        top: false,
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Text.rich(
              TextSpan(
                children: [
                  TextSpan(
                    text: '${context.tr('orders_total_label')}: ',
                    style: StylesManager.subtitleRegular(colors.onSurface)
                        .copyWith(
                      fontSize: AppSizes.sp14,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                  TextSpan(
                    text: totalPrice,
                    style: StylesManager.languageLabel(
                      ColorsManager.otpActiveBorder,
                    ).copyWith(
                      fontSize: AppSizes.sp15,
                      fontWeight: FontWeight.w800,
                    ),
                  ),
                  TextSpan(
                    text: ' ${context.tr('course_details_currency_jod')}',
                    style: StylesManager.subtitleRegular(colors.onSurface)
                        .copyWith(
                      fontSize: AppSizes.sp14,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                ],
              ),
              textAlign: TextAlign.start,
            ),
            SizedBox(height: AppSizes.h14),
            // RTL: Accept (start/right, wider) → Reject (end/left).
            Row(
              children: [
                Expanded(
                  flex: 3,
                  child: PrimaryButton(
                    label: context.tr('orders_accept_and_pay'),
                    showForwardIcon: true,
                    height: AppSizes.h40,
                    onPressed: onAccept,
                  ),
                ),
                SizedBox(width: AppSizes.p10),
                Expanded(
                  flex: 2,
                  child: SecondaryButton(
                    height: AppSizes.h40,
                    onPressed: onReject,
                    child: Row(
                      mainAxisAlignment: MainAxisAlignment.center,
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Flexible(
                          child: Text(
                            context.tr('orders_reject'),
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: StylesManager.buttonLabel(
                              ColorsManager.error,
                            ).copyWith(fontSize: AppSizes.sp13),
                          ),
                        ),
                        SizedBox(width: AppSizes.p6),
                        Container(
                          width: AppSizes.w(16),
                          height: AppSizes.w(16),
                          decoration: const BoxDecoration(
                            color: ColorsManager.error,
                            shape: BoxShape.circle,
                          ),
                          alignment: Alignment.center,
                          child: Icon(
                            Icons.close_rounded,
                            color: ColorsManager.white,
                            size: AppSizes.sp10,
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}

class _DeliveredFooter extends StatelessWidget {
  const _DeliveredFooter({
    required this.onFreeEdit,
    required this.onChat,
  });

  final VoidCallback onFreeEdit;
  final VoidCallback onChat;

  @override
  Widget build(BuildContext context) {
    final colors = context.appColors;
    final isDark = context.isDarkMode;

    return Container(
      padding: EdgeInsetsDirectional.only(
        start: AppSizes.p16,
        end: AppSizes.p16,
        top: AppSizes.h12,
        bottom: AppSizes.h12,
      ),
      decoration: BoxDecoration(
        color: isDark ? colors.sheet : ColorsManager.white,
        boxShadow: [
          BoxShadow(
            color: ColorsManager.black.withValues(alpha: 0.06),
            blurRadius: AppSizes.w(14),
            offset: Offset(0, -AppSizes.h(3)),
          ),
        ],
      ),
      child: SafeArea(
        top: false,
        child: Row(
          children: [
            Expanded(
              child: PrimaryButton(
                label: context.tr('orders_request_free_edit'),
                height: AppSizes.h40,
                onPressed: onFreeEdit,
              ),
            ),
            SizedBox(width: AppSizes.p10),
            Expanded(
              child: SecondaryButton(
                height: AppSizes.h40,
                onPressed: onChat,
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.center,
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    // Icon first → sits on the start/right of the label in RTL.
                    Icon(
                      Icons.chat_bubble_outline_rounded,
                      size: AppSizes.sp14,
                      color: colors.onSurface,
                    ),
                    SizedBox(width: AppSizes.p6),
                    Flexible(
                      child: Text(
                        context.tr('orders_start_chat'),
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: StylesManager.buttonLabel(colors.onSurface)
                            .copyWith(fontSize: AppSizes.sp12),
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
