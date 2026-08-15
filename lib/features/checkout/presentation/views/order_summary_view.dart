import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:elite_academy/core/utils/app_sizes.dart';
import 'package:elite_academy/core/widgets/feature_sheet_scaffold.dart';
import 'package:elite_academy/core/widgets/primary_button.dart';
import 'package:elite_academy/features/checkout/domain/entities/order_summary_data.dart';
import 'package:elite_academy/features/checkout/presentation/view_models/order_summary_view_model.dart';
import 'package:elite_academy/features/checkout/presentation/views/upload_receipt_view.dart';
import 'package:elite_academy/features/checkout/presentation/widgets/order_course_card.dart';
import 'package:elite_academy/features/checkout/presentation/widgets/order_pricing_card.dart';
import 'package:elite_academy/features/checkout/presentation/widgets/payment_details_section.dart';

class OrderSummaryView extends StatelessWidget {
  const OrderSummaryView({super.key, this.data});

  static const String routeName = '/order-summary';

  final OrderSummaryData? data;

  @override
  Widget build(BuildContext context) {
    return ChangeNotifierProvider(
      create: (_) => OrderSummaryViewModel(data: data),
      child: const _OrderSummaryBody(),
    );
  }
}

class _OrderSummaryBody extends StatelessWidget {
  const _OrderSummaryBody();

  @override
  Widget build(BuildContext context) {
    final vm = context.watch<OrderSummaryViewModel>();
    final data = vm.data;

    return FeatureSheetScaffold(
      title: context.tr('order_summary_title'),
      backStyle: FeatureBackStyle.navy,
      footer: SafeArea(
        top: false,
        child: Padding(
          padding: EdgeInsetsDirectional.only(
            start: AppSizes.p16,
            end: AppSizes.p16,
            bottom: AppSizes.h12,
            top: AppSizes.h8,
          ),
          child: PrimaryButton(
            label: context.tr('order_summary_continue'),
            showForwardIcon: true,
            onPressed: () {
              Navigator.of(context).push(
                MaterialPageRoute<void>(
                  builder: (_) => const UploadReceiptView(),
                ),
              );
            },
          ),
        ),
      ),
      body: ListView(
        padding: EdgeInsetsDirectional.only(
          start: AppSizes.p16,
          end: AppSizes.p16,
          top: AppSizes.h16,
          bottom: AppSizes.h8,
        ),
        children: [
          OrderCourseCard(data: data),
          SizedBox(height: AppSizes.h14),
          OrderPricingCard(
            price: data.price,
            priceLabelKey: data.priceLabelKey,
          ),
          SizedBox(height: AppSizes.h20),
          PaymentDetailsSection(
            payment: data.payment,
            showMethodPicker: data.isService,
            selectedMethod: vm.method,
            onMethodChanged: vm.selectMethod,
          ),
        ],
      ),
    );
  }
}
