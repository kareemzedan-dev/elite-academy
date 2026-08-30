import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:elite_academy/core/extensions/localization_extension.dart';
import 'package:elite_academy/core/extensions/theme_extension.dart';
import 'package:elite_academy/core/theme/styles_manager.dart';
import 'package:elite_academy/core/utils/app_sizes.dart';
import 'package:elite_academy/core/widgets/feature_sheet_scaffold.dart';
import 'package:elite_academy/core/widgets/primary_button.dart';
import 'package:elite_academy/core/widgets/app_remote_image.dart';
import 'package:elite_academy/features/services/domain/entities/service_item.dart';
import 'package:elite_academy/features/services/presentation/views/service_request_view.dart';
import 'package:elite_academy/features/services/presentation/widgets/service_shared_widgets.dart';

class ServiceDetailsView extends StatelessWidget {
  const ServiceDetailsView({super.key, required this.service});

  static const String routeName = '/service-details';

  final ServiceItem service;

  void _openRequest(BuildContext context) {
    debugPrint(
      '[OrderFlow] Buy clicked → navigation only '
      '(serviceId=${service.id})',
    );
    Navigator.of(context).push(
      MaterialPageRoute<void>(
        builder: (_) => ServiceRequestView(service: service),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final colors = context.appColors;
    final price = service.startingPrice;

    return FeatureSheetScaffold(
      title: context.displayText(service.titleKey),
      backStyle: FeatureBackStyle.navy,
      footer: price != null && !service.isQuote
          ? ServicePriceFooter(
              price: price,
              buttonLabel: context.displayText(service.detailsCtaKey),
              onPressed: () => _openRequest(context),
            )
          : SafeArea(
              top: false,
              child: Padding(
                padding: EdgeInsetsDirectional.only(
                  start: AppSizes.p20,
                  end: AppSizes.p20,
                  bottom: AppSizes.h16,
                  top: AppSizes.h8,
                ),
                child: PrimaryButton(
                  label: context.displayText(service.detailsCtaKey),
                  onPressed: () => _openRequest(context),
                ),
              ),
            ),
      body: ListView(
        padding: EdgeInsetsDirectional.only(
          start: AppSizes.p20,
          end: AppSizes.p20,
          top: AppSizes.h16,
          bottom: AppSizes.h16,
        ),
        children: [
          ClipRRect(
            borderRadius: BorderRadius.circular(AppSizes.r20),
            child: AspectRatio(
              aspectRatio: 1.35,
              child: AppRemoteImage(
                src: service.imageAsset,
                fit: BoxFit.contain,
              ),
            ),
          ),
          SizedBox(height: AppSizes.h16),
          Text(
            context.displayText(service.descriptionKey),
            textAlign: TextAlign.center,
            style: StylesManager.subtitleRegular(colors.subtitle).copyWith(
              fontSize: AppSizes.sp13,
              height: 1.55,
            ),
          ),
          SizedBox(height: AppSizes.h16),
          if (service.detailRows.isNotEmpty)
            ServiceDetailsTable(rows: service.detailRows)
          else if (service.infoBoxKey != null)
            ServiceInfoBox(textKey: service.infoBoxKey!),
        ],
      ),
    );
  }
}
