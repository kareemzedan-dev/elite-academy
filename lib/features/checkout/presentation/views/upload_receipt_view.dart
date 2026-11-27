import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:elite_academy/core/widgets/app_error_sheet.dart';
import 'package:elite_academy/core/navigation/app_routes.dart';
import 'package:elite_academy/core/theme/colors_manager.dart';
import 'package:elite_academy/core/theme/styles_manager.dart';
import 'package:elite_academy/core/utils/app_sizes.dart';
import 'package:elite_academy/core/widgets/feature_sheet_scaffold.dart';
import 'package:elite_academy/core/widgets/info_note_bubble.dart';
import 'package:elite_academy/core/widgets/primary_button.dart';
import 'package:elite_academy/features/checkout/domain/entities/order_summary_data.dart';
import 'package:elite_academy/features/checkout/presentation/cubits/upload_receipt_cubit.dart';
import 'package:elite_academy/features/checkout/presentation/widgets/order_confirmation_sheet.dart';
import 'package:elite_academy/features/home/presentation/views/shell_tab_navigator.dart';
import 'package:elite_academy/features/checkout/presentation/widgets/receipt_upload_zone.dart';
import 'package:elite_academy/features/orders/domain/usecases/accept_order_quote_usecase.dart';
import 'package:elite_academy/features/orders/domain/usecases/create_order_usecase.dart';
import 'package:elite_academy/features/orders/domain/usecases/upload_order_payment_receipt_usecase.dart';

class UploadReceiptView extends StatelessWidget {
  const UploadReceiptView({
    super.key,
    required this.draft,
    this.paymentMethod = PaymentMethod.bank,
  });

  static const String routeName = '/upload-receipt';

  /// Local checkout draft. Order is created only on final submit.
  final OrderSummaryData draft;
  final PaymentMethod paymentMethod;

  @override
  Widget build(BuildContext context) {
    return BlocProvider(
      create: (_) => UploadReceiptCubit(
        createOrderUseCase: context.read<CreateOrderUseCase>(),
        uploadOrderPaymentReceiptUseCase:
            context.read<UploadOrderPaymentReceiptUseCase>(),
        acceptOrderQuoteUseCase: context.read<AcceptOrderQuoteUseCase>(),
        draft: draft,
        paymentMethod: paymentMethod,
      ),
      child: const _UploadReceiptBody(),
    );
  }
}

class _UploadReceiptBody extends StatelessWidget {
  const _UploadReceiptBody();

  Future<void> _submit(BuildContext context) async {
    final cubit = context.read<UploadReceiptCubit>();
    if (cubit.state.isSubmitting) return;

    final ok = await cubit.submit();
    if (!ok || !context.mounted) {
      final failure = cubit.state.failure;
      if (failure != null && context.mounted) {
        showFailurePopup(context, failure);
      }
      return;
    }

    await OrderConfirmationSheet.show(
      context,
      onGoToOrders: () {
        Navigator.of(context).pop();
        AppRoutes.openHome(context, tab: ShellTabNavigator.orders);
      },
      onContinueBrowsing: () {
        Navigator.of(context).pop();
        AppRoutes.openHome(context);
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    final cubit = context.watch<UploadReceiptCubit>();
    final state = cubit.state;

    return FeatureSheetScaffold(
      title: context.tr('upload_receipt_title'),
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
            label: context.tr('upload_receipt_submit'),
            isLoading: state.isSubmitting,
            onPressed: state.canSubmit ? () => _submit(context) : null,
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
          ReceiptUploadZone(
            receipt: state.receipt,
            onTap: cubit.pickReceipt,
          ),
          SizedBox(height: AppSizes.h16),
          InfoNoteBubble(
            text: context.tr('upload_receipt_review_note'),
          ),
          if (state.errorKey != null) ...[
            SizedBox(height: AppSizes.h12),
            Text(
              context.tr(state.errorKey!),
              style: StylesManager.subtitleRegular(ColorsManager.error)
                  .copyWith(fontSize: AppSizes.sp12),
            ),
          ],
        ],
      ),
    );
  }
}
