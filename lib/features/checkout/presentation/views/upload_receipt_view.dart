import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:elite_academy/core/navigation/app_routes.dart';
import 'package:elite_academy/core/theme/colors_manager.dart';
import 'package:elite_academy/core/theme/styles_manager.dart';
import 'package:elite_academy/core/utils/app_sizes.dart';
import 'package:elite_academy/core/widgets/feature_sheet_scaffold.dart';
import 'package:elite_academy/core/widgets/info_note_bubble.dart';
import 'package:elite_academy/core/widgets/primary_button.dart';
import 'package:elite_academy/features/checkout/presentation/view_models/upload_receipt_view_model.dart';
import 'package:elite_academy/features/checkout/presentation/widgets/order_confirmation_sheet.dart';
import 'package:elite_academy/features/checkout/presentation/widgets/receipt_upload_zone.dart';

class UploadReceiptView extends StatelessWidget {
  const UploadReceiptView({super.key});

  static const String routeName = '/upload-receipt';

  @override
  Widget build(BuildContext context) {
    return ChangeNotifierProvider(
      create: (_) => UploadReceiptViewModel(),
      child: const _UploadReceiptBody(),
    );
  }
}

class _UploadReceiptBody extends StatelessWidget {
  const _UploadReceiptBody();

  Future<void> _submit(BuildContext context) async {
    final vm = context.read<UploadReceiptViewModel>();
    final ok = await vm.submit();
    if (!ok || !context.mounted) return;

    await OrderConfirmationSheet.show(
      context,
      onGoToOrders: () {
        Navigator.of(context).pop();
        Navigator.of(context).pushNamedAndRemoveUntil(
          AppRoutes.home,
          (_) => false,
        );
      },
      onContinueBrowsing: () {
        Navigator.of(context).pop();
        Navigator.of(context).pushNamedAndRemoveUntil(
          AppRoutes.home,
          (_) => false,
        );
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    final vm = context.watch<UploadReceiptViewModel>();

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
            isLoading: vm.isSubmitting,
            onPressed: vm.canSubmit ? () => _submit(context) : null,
          ),
        ),
      ),
      body: ListView(
        padding: EdgeInsetsDirectional.only(
          start: AppSizes.p16,
          end: AppSizes.p16,
          top: AppSizes.h20,
          bottom: AppSizes.h8,
        ),
        children: [
          ReceiptUploadZone(
            receipt: vm.receipt,
            onTap: vm.pickReceipt,
          ),
          if (vm.errorKey != null) ...[
            SizedBox(height: AppSizes.h10),
            Text(
              context.tr(vm.errorKey!),
              textAlign: TextAlign.center,
              style: StylesManager.subtitleRegular(ColorsManager.error)
                  .copyWith(fontSize: AppSizes.sp12),
            ),
          ],
          SizedBox(height: AppSizes.h16),
          InfoNoteBubble(
            text: context.tr('upload_receipt_review_note'),
            textAlign: TextAlign.center,
          ),
        ],
      ),
    );
  }
}
