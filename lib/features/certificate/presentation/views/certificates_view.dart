import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';
import 'package:elite_academy/core/utils/app_sizes.dart';
import 'package:elite_academy/core/widgets/feature_sheet_scaffold.dart';
import 'package:elite_academy/features/certificate/presentation/view_models/certificates_view_model.dart';
import 'package:elite_academy/features/certificate/presentation/views/certificate_preview_view.dart';
import 'package:elite_academy/features/certificate/presentation/widgets/certificate_card.dart';

class CertificatesView extends StatelessWidget {
  const CertificatesView({super.key});

  static const String routeName = '/certificates';

  @override
  Widget build(BuildContext context) {
    const vm = CertificatesViewModel();

    return FeatureSheetScaffold(
      title: 'certificates_title'.tr(),
      backStyle: FeatureBackStyle.navy,
      body: ListView.separated(
        padding: EdgeInsetsDirectional.only(
          start: AppSizes.p16,
          end: AppSizes.p16,
          top: AppSizes.h20,
          bottom: AppSizes.h24,
        ),
        itemCount: vm.items.length,
        separatorBuilder: (_, _) => SizedBox(height: AppSizes.h12),
        itemBuilder: (context, index) {
          final item = vm.items[index];
          return CertificateCard(
            item: item,
            onTap: () {
              Navigator.of(context).push(
                MaterialPageRoute<void>(
                  builder: (_) => CertificatePreviewView(item: item),
                ),
              );
            },
          );
        },
      ),
    );
  }
}
