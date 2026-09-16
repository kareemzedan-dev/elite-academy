import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:elite_academy/core/error/failure_message.dart';
import 'package:elite_academy/core/error/failures.dart';
import 'package:elite_academy/core/utils/app_sizes.dart';
import 'package:elite_academy/core/widgets/feature_sheet_scaffold.dart';
import 'package:elite_academy/core/widgets/primary_button.dart';
import 'package:elite_academy/core/widgets/shimmer/shimmer_skeletons.dart';
import 'package:elite_academy/features/checkout/domain/entities/order_summary_data.dart';
import 'package:elite_academy/features/checkout/presentation/cubits/order_summary_cubit.dart';
import 'package:elite_academy/features/checkout/presentation/views/upload_receipt_view.dart';
import 'package:elite_academy/features/checkout/presentation/widgets/order_course_card.dart';
import 'package:elite_academy/features/checkout/presentation/widgets/order_pricing_card.dart';
import 'package:elite_academy/features/checkout/presentation/widgets/payment_details_section.dart';
import 'package:elite_academy/features/support/domain/usecases/get_payment_settings_usecase.dart';

class OrderSummaryView extends StatelessWidget {
  const OrderSummaryView({super.key, required this.data});

  static const String routeName = '/order-summary';

  final OrderSummaryData data;

  @override
  Widget build(BuildContext context) {
    return BlocProvider(
      create: (_) => OrderSummaryCubit(
        getPaymentSettingsUseCase: context.read<GetPaymentSettingsUseCase>(),
        data: data,
      )..loadPaymentSettings(),
      child: const _OrderSummaryBody(),
    );
  }
}

class _OrderSummaryBody extends StatefulWidget {
  const _OrderSummaryBody();

  @override
  State<_OrderSummaryBody> createState() => _OrderSummaryBodyState();
}

class _OrderSummaryBodyState extends State<_OrderSummaryBody> {
  late final TextEditingController _couponController;

  @override
  void initState() {
    super.initState();
    _couponController = TextEditingController();
  }

  @override
  void dispose() {
    _couponController.dispose();
    super.dispose();
  }

  void _onContinue() {
    final cubit = context.read<OrderSummaryCubit>();
    final draft = cubit.checkoutDraft();
    debugPrint(
      '[OrderFlow] Continue → navigation only '
      '(no create; courseId=${draft.courseId} serviceId=${draft.serviceId})',
    );
    Navigator.of(context).push(
      MaterialPageRoute<void>(
        builder: (_) => UploadReceiptView(
          draft: draft,
          paymentMethod: cubit.state.method,
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final cubit = context.watch<OrderSummaryCubit>();
    final state = cubit.state;
    final data = state.data;
    final couponError = state.couponError == null
        ? null
        : failureMessage(UnknownFailure(message: state.couponError!));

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
            onPressed: _onContinue,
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
            originalPrice: data.originalPrice,
            priceLabelKey: data.priceLabelKey,
            discountAmount: data.discountAmount,
            showCouponField: true,
            couponController: _couponController,
            isApplyingCoupon: false,
            couponError: couponError,
            couponAppliedLocally: state.couponAppliedLocally,
            onCouponCodeChanged: cubit.onCouponCodeChanged,
            onApplyCoupon: cubit.applyCoupon,
          ),
          SizedBox(height: AppSizes.h20),
          if (state.isLoadingPayment)
            const PaymentDetailsShimmer()
          else
            PaymentDetailsSection(
              payment: data.payment,
              ways: state.paymentWays,
              selectedWayId: state.selectedWayId,
              selectedMethod: state.method,
              onWayChanged: cubit.selectWay,
              onMethodChanged: cubit.selectMethod,
            ),
        ],
      ),
    );
  }
}
