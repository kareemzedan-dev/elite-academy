import 'dart:io';

import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:image_picker/image_picker.dart';
import 'package:elite_academy/core/auth/auth_prompt_reason.dart';
import 'package:elite_academy/core/auth/auth_required_action.dart';
import 'package:elite_academy/core/widgets/app_error_sheet.dart';
import 'package:elite_academy/core/extensions/localization_extension.dart';
import 'package:elite_academy/core/extensions/theme_extension.dart';
import 'package:elite_academy/core/navigation/app_routes.dart';
import 'package:elite_academy/core/theme/colors_manager.dart';
import 'package:elite_academy/core/theme/styles_manager.dart';
import 'package:elite_academy/core/utils/app_sizes.dart';
import 'package:elite_academy/core/utils/assets_manager.dart';
import 'package:elite_academy/core/widgets/app_asset_icon.dart';
import 'package:elite_academy/core/widgets/app_upload_zone.dart';
import 'package:elite_academy/core/widgets/feature_sheet_scaffold.dart';
import 'package:elite_academy/core/widgets/primary_button.dart';
import 'package:elite_academy/features/checkout/domain/entities/order_summary_data.dart';
import 'package:elite_academy/features/checkout/presentation/views/order_summary_view.dart';
import 'package:elite_academy/features/checkout/presentation/widgets/order_confirmation_sheet.dart';
import 'package:elite_academy/features/home/presentation/views/shell_tab_navigator.dart';
import 'package:elite_academy/features/orders/domain/usecases/create_order_usecase.dart';
import 'package:elite_academy/features/services/domain/entities/service_item.dart';
import 'package:elite_academy/features/services/domain/usecases/get_service_by_id_usecase.dart';
import 'package:elite_academy/features/services/presentation/cubits/service_request_cubit.dart';
import 'package:elite_academy/features/services/presentation/widgets/service_shared_widgets.dart';

class ServiceRequestView extends StatelessWidget {
  const ServiceRequestView({super.key, required this.service});

  static const String routeName = '/service-request';

  final ServiceItem service;

  @override
  Widget build(BuildContext context) {
    return BlocProvider(
      create: (_) => ServiceRequestCubit(
        service: service,
        createOrderUseCase: context.read<CreateOrderUseCase>(),
        getServiceByIdUseCase: context.read<GetServiceByIdUseCase>(),
      ),
      child: const _ServiceRequestBody(),
    );
  }
}

class _ServiceRequestBody extends StatelessWidget {
  const _ServiceRequestBody();

  Future<void> _submit(BuildContext context) async {
    final cubit = context.read<ServiceRequestCubit>();
    final service = cubit.state.service;
    debugPrint(
      '[OrderFlowDebug] submit button handler canSubmit=${cubit.state.canSubmit} '
      'isQuote=${service.isQuote}',
    );
    cubit.debugLogSubmitSnapshot('button-handler');

    if (!cubit.state.canSubmit) return;

    // Paid services: keep form local and continue to checkout — NO create yet.
    if (!service.isQuote) {
      final fields = cubit.buildRequestFields();
      if (fields == null) return;
      debugPrint(
        '[OrderFlow] Paid service form continue → navigation only '
        '(no create; serviceId=${service.id})',
      );
      if (!context.mounted) return;
      await Navigator.of(context).push(
        MaterialPageRoute<void>(
          builder: (_) => OrderSummaryView(
            data: OrderSummaryData.fromService(
              service,
              requestFields: fields,
              attachment: cubit.attachmentFromPickedFile(),
              extraAttachments: cubit.extraAttachmentsFromPickedFiles(),
            ),
          ),
        ),
      );
      return;
    }

    // Quote services: this button is the final confirmation.
    final order = await cubit.submitQuoteRequest();
    if (order == null || !context.mounted) return;

    await OrderConfirmationSheet.show(
      context,
      titleKey: 'service_quote_success_title',
      bodyKey: 'service_quote_success_body',
      illustrationAsset: AssetsManager.orderSuccessIllustration,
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
    final isDark = context.isDarkMode;
    final cubit = context.watch<ServiceRequestCubit>();
    final state = cubit.state;
    final service = state.service;
    cubit.debugLogFormRebuild(reason: 'ServiceRequestBody.build');

    return BlocListener<ServiceRequestCubit, ServiceRequestState>(
      listenWhen: (previous, current) =>
          previous.pickErrorKey != current.pickErrorKey ||
          previous.failure != current.failure,
      listener: (context, state) {
        if (state.pickErrorKey != null) {
          showErrorPopup(context, state.pickErrorKey!);
        }
        final failure = state.failure;
        if (failure != null) {
          showFailurePopup(context, failure);
        }
      },
      child: FeatureSheetScaffold(
        title: context.displayText(service.formTitleKey),
        backStyle: FeatureBackStyle.navy,
        footer: SafeArea(
          top: false,
          child: Padding(
            padding: EdgeInsetsDirectional.only(
              start: AppSizes.p20,
              end: AppSizes.p20,
              bottom: AppSizes.h16,
              top: AppSizes.h8,
            ),
            child: PrimaryButton(
              label: context.displayText(service.formSubmitKey),
              showForwardIcon: true,
              isLoading: state.isSubmitting,
              onPressed: state.canSubmit
                  ? () {
                      AuthRequiredAction.run(
                        context,
                        reason: AuthPromptReason.checkout,
                        onAuthenticated: () => _submit(context),
                      );
                    }
                  : null,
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
            ServiceSummaryCard(service: service),
            SizedBox(height: AppSizes.h20),
            if (state.isLoadingSchema)
              const Padding(
                padding: EdgeInsets.only(bottom: 16),
                child: Center(child: CircularProgressIndicator()),
              ),
            if (service.requestFormFields.isNotEmpty) ...[
              ..._schemaFields(context, cubit, state, isDark),
              if (service.requestFormFields.every((f) => !f.isFile)) ...[
                SizedBox(height: AppSizes.h16),
                _uploadSection(context, cubit, state, isDark),
              ],
            ] else if (service.formType == ServiceFormType.lessons) ...[
              const ServiceFormSectionHeader(
                labelKey: 'service_form_subject_label',
              ),
              SizedBox(height: AppSizes.h10),
              _ServiceTextField(
                hintKey: 'service_form_subject_hint',
                onChanged: cubit.setSubject,
                prefixIconAsset: AssetsManager.bookIcon,
              ),
              SizedBox(height: AppSizes.h16),
              const ServiceFormSectionHeader(
                labelKey: 'service_form_level_label',
              ),
              SizedBox(height: AppSizes.h10),
              _ServiceTextField(
                hintKey: 'service_form_level_hint',
                onChanged: cubit.setLevel,
                prefixIconAsset: AssetsManager.medalStarIcon,
              ),
              SizedBox(height: AppSizes.h16),
              const ServiceFormSectionHeader(
                labelKey: 'service_form_sessions_label',
              ),
              SizedBox(height: AppSizes.h10),
              _SessionsDropdown(
                value: state.sessions,
                onChanged: cubit.setSessions,
              ),
            ] else ...[
              ServiceFormSectionHeader(
                labelKey: service.descriptionLabelKey ??
                    'service_form_specialty_label',
                iconAsset: service.formType == ServiceFormType.thesis
                    ? AssetsManager.documentIcon
                    : AssetsManager.briefcaseIcon,
              ),
              SizedBox(height: AppSizes.h10),
              _ServiceTextField(
                hintKey: service.descriptionHintKey ??
                    'service_form_specialty_hint',
                onChanged: cubit.setDescription,
                minLines: 4,
                maxLines: 6,
              ),
              SizedBox(height: AppSizes.h16),
              _uploadSection(context, cubit, state, isDark),
            ],
          ],
        ),
      ),
    );
  }

  List<Widget> _schemaFields(
    BuildContext context,
    ServiceRequestCubit cubit,
    ServiceRequestState state,
    bool isDark,
  ) {
    final fields = state.service.requestFormFields
        .where((field) => field.key.isNotEmpty)
        .toList();
    final widgets = <Widget>[];
    for (var i = 0; i < fields.length; i++) {
      final field = fields[i];
      if (i > 0) widgets.add(SizedBox(height: AppSizes.h16));
      widgets.add(
        ServiceFormSectionHeader(
          labelKey: _schemaFieldTitle(context, field),
          iconAsset: field.isFile
              ? AssetsManager.documentIcon
              : (field.isDate
                  ? AssetsManager.medalStarIcon
                  : AssetsManager.briefcaseIcon),
        ),
      );
      widgets.add(SizedBox(height: AppSizes.h10));
      if (field.isFile) {
        cubit.debugLogFieldRender(
          field: field,
          widgetKind: 'file',
          controller: null,
        );
        widgets.add(
          _SchemaFileField(
            field: field,
            file: state.fieldFiles[field.instanceId],
            isPicking: state.isPickingFile,
            onPick: () => cubit.pickFieldFile(field),
            onRemove: () => cubit.clearFieldFile(field),
          ),
        );
      } else if (field.isDate) {
        cubit.debugLogFieldRender(
          field: field,
          widgetKind: 'date',
          controller: null,
        );
        widgets.add(
          _SchemaDateField(
            value: state.fieldValueFor(field),
            hint: field.displayLabel,
            onPick: () => _pickDate(context, cubit, field.instanceId),
          ),
        );
      } else if (field.options.isNotEmpty) {
        cubit.debugLogFieldRender(
          field: field,
          widgetKind: 'dropdown',
          controller: null,
        );
        widgets.add(
          _SchemaDropdown(
            value: state.fieldValueFor(field),
            options: field.options,
            onChanged: (value) => cubit.setFieldValue(field.instanceId, value),
          ),
        );
      } else {
        final controller = cubit.controllerFor(field);
        cubit.debugLogFieldRender(
          field: field,
          widgetKind: 'text',
          controller: controller,
        );
        widgets.add(
          _ServiceTextField(
            hintKey: field.displayLabel,
            controller: controller,
            minLines: field.isLongText ? 4 : 1,
            maxLines: field.isLongText ? 6 : 1,
            onChanged: (_) {
              cubit.debugLogTyped(field);
              cubit.syncControllersIntoState();
            },
          ),
        );
      }
    }
    return widgets;
  }

  String _schemaFieldTitle(BuildContext context, ServiceFormField field) {
    final label = field.displayLabel;
    if (field.required) return label;
    return '$label (${context.displayText('field_optional')})';
  }

  Future<void> _pickDate(
    BuildContext context,
    ServiceRequestCubit cubit,
    String key,
  ) async {
    final now = DateTime.now();
    final current = cubit.state.fieldValues[key];
    final parsed = DateTime.tryParse(current ?? '');
    final picked = await showDatePicker(
      context: context,
      locale: context.locale,
      initialDate: parsed ?? now,
      firstDate: DateTime(now.year - 10),
      lastDate: DateTime(now.year + 5, 12, 31),
      helpText: context.tr('service_form_pick_date'),
    );
    if (picked == null) return;
    final value =
        '${picked.year.toString().padLeft(4, '0')}-${picked.month.toString().padLeft(2, '0')}-${picked.day.toString().padLeft(2, '0')}';
    cubit.setFieldValue(key, value);
  }

  Widget _uploadSection(
    BuildContext context,
    ServiceRequestCubit cubit,
    ServiceRequestState state,
    bool isDark,
  ) {
    final colors = context.appColors;
    final service = state.service;
    return Column(
      children: [
        ServiceFormSectionHeader(
          labelKey: service.uploadLabelKey ??
              'service_form_upload_instructions_label',
          iconAsset: AssetsManager.assignmentUploadIcon,
        ),
        SizedBox(height: AppSizes.h10),
        Container(
          padding: EdgeInsets.all(AppSizes.p12),
          decoration: BoxDecoration(
            color: isDark ? colors.surface : ColorsManager.lightGray,
            borderRadius: BorderRadius.circular(AppSizes.r16),
          ),
          child: Stack(
            alignment: Alignment.center,
            children: [
              AbsorbPointer(
                absorbing: state.isPickingFile,
                child: AppUploadZone(
                  onTap: cubit.pickFile,
                  hintTitleKey: service.uploadHintTitleKey ??
                      'service_form_upload_instructions_title',
                  hintActionKey: 'upload_receipt_hint_action',
                  formatsKey: 'upload_receipt_hint_formats',
                  preview: state.uploadedFile == null
                      ? null
                      : _SelectedImagePreview(
                          file: state.uploadedFile!,
                          onChange: cubit.pickFile,
                          onRemove: cubit.clearFile,
                        ),
                ),
              ),
              if (state.isPickingFile)
                const Padding(
                  padding: EdgeInsets.all(24),
                  child: CircularProgressIndicator(),
                ),
            ],
          ),
        ),
      ],
    );
  }
}

class _SchemaFileField extends StatelessWidget {
  const _SchemaFileField({
    required this.field,
    required this.file,
    required this.isPicking,
    required this.onPick,
    required this.onRemove,
  });

  final ServiceFormField field;
  final XFile? file;
  final bool isPicking;
  final VoidCallback onPick;
  final VoidCallback onRemove;

  @override
  Widget build(BuildContext context) {
    return AbsorbPointer(
      absorbing: isPicking,
      child: Stack(
        alignment: Alignment.center,
        children: [
          AppUploadZone(
            onTap: onPick,
            hintTitleKey: field.displayLabel,
            hintActionKey: 'upload_receipt_hint_action',
            formatsKey: 'upload_receipt_hint_formats',
            preview: file == null
                ? null
                : _SelectedImagePreview(
                    file: file!,
                    onChange: onPick,
                    onRemove: onRemove,
                  ),
          ),
          if (isPicking)
            const Padding(
              padding: EdgeInsets.all(24),
              child: CircularProgressIndicator(),
            ),
        ],
      ),
    );
  }
}

String _formatStoredDate(BuildContext context, String value) {
  final parsed = DateTime.tryParse(value);
  if (parsed == null) return value;
  return DateFormat.yMMMd(context.locale.toString()).format(parsed);
}

class _SchemaDateField extends StatelessWidget {
  const _SchemaDateField({
    required this.value,
    required this.hint,
    required this.onPick,
  });

  final String value;
  final String hint;
  final VoidCallback onPick;

  @override
  Widget build(BuildContext context) {
    final colors = context.appColors;
    final isDark = context.isDarkMode;
    return InkWell(
      onTap: onPick,
      borderRadius: BorderRadius.circular(AppSizes.r16),
      child: InputDecorator(
        decoration: InputDecoration(
          hintText: hint,
          filled: true,
          fillColor: isDark ? colors.surface : ColorsManager.white,
          border: OutlineInputBorder(
            borderRadius: BorderRadius.circular(AppSizes.r16),
            borderSide: BorderSide(color: colors.tileBorder),
          ),
          enabledBorder: OutlineInputBorder(
            borderRadius: BorderRadius.circular(AppSizes.r16),
            borderSide: BorderSide(color: colors.tileBorder),
          ),
          contentPadding: EdgeInsets.all(AppSizes.p14),
        ),
        child: Row(
          children: [
            Expanded(
              child: Text(
                value.isEmpty
                    ? (hint.isNotEmpty
                        ? hint
                        : context.tr('service_form_pick_date'))
                    : _formatStoredDate(context, value),
                style: StylesManager.subtitleRegular(
                  value.isEmpty ? colors.subtitle : colors.onSurface,
                ).copyWith(fontSize: AppSizes.sp13),
              ),
            ),
            Icon(
              Icons.calendar_today_outlined,
              size: AppSizes.sp16,
              color: ColorsManager.primary,
            ),
          ],
        ),
      ),
    );
  }
}

class _SchemaDropdown extends StatelessWidget {
  const _SchemaDropdown({
    required this.value,
    required this.options,
    required this.onChanged,
  });

  final String value;
  final List<String> options;
  final ValueChanged<String> onChanged;

  @override
  Widget build(BuildContext context) {
    final colors = context.appColors;
    final isDark = context.isDarkMode;
    final items = value.isNotEmpty && !options.contains(value)
        ? [value, ...options]
        : options;
    return Container(
      padding: EdgeInsets.symmetric(horizontal: AppSizes.p14),
      decoration: BoxDecoration(
        color: isDark ? colors.surface : ColorsManager.lightGray,
        borderRadius: BorderRadius.circular(AppSizes.r16),
        border: Border.all(color: colors.tileBorder),
      ),
      child: DropdownButtonHideUnderline(
        child: DropdownButton<String>(
          value: value.isEmpty ? null : value,
          hint: Text(
            context.tr('service_form_specialty_hint'),
            style: StylesManager.subtitleRegular(colors.subtitle)
                .copyWith(fontSize: AppSizes.sp13),
          ),
          isExpanded: true,
          items: items
              .map(
                (item) => DropdownMenuItem(
                  value: item,
                  child: Text(
                    item,
                    style: StylesManager.languageLabel(colors.onSurface)
                        .copyWith(fontSize: AppSizes.sp14),
                  ),
                ),
              )
              .toList(),
          onChanged: (item) {
            if (item != null) onChanged(item);
          },
        ),
      ),
    );
  }
}

bool _isImageFile(String name) {
  final lower = name.toLowerCase();
  return lower.endsWith('.png') ||
      lower.endsWith('.jpg') ||
      lower.endsWith('.jpeg') ||
      lower.endsWith('.webp') ||
      lower.endsWith('.gif');
}

class _SelectedImagePreview extends StatelessWidget {
  const _SelectedImagePreview({
    required this.file,
    required this.onChange,
    required this.onRemove,
  });

  final XFile file;
  final VoidCallback onChange;
  final VoidCallback onRemove;

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        ClipRRect(
          borderRadius: BorderRadius.circular(AppSizes.r12),
          child: _isImageFile(file.name)
              ? Image.file(
                  File(file.path),
                  height: AppSizes.h(160),
                  width: double.infinity,
                  fit: BoxFit.cover,
                  matchTextDirection: false,
                )
              : Container(
                  height: AppSizes.h(88),
                  width: double.infinity,
                  alignment: Alignment.center,
                  color: context.appColors.surface,
                  child: Icon(
                    Icons.insert_drive_file_outlined,
                    size: AppSizes.sp32,
                    color: ColorsManager.primary,
                  ),
                ),
        ),
        SizedBox(height: AppSizes.h8),
        Text(
          file.name,
          textAlign: TextAlign.center,
          maxLines: 1,
          overflow: TextOverflow.ellipsis,
          style: StylesManager.subtitleRegular(context.appColors.subtitle)
              .copyWith(fontSize: AppSizes.sp12),
        ),
        SizedBox(height: AppSizes.h4),
        Row(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            TextButton(
              onPressed: onChange,
              child: Text(
                context.tr('upload_receipt_change'),
                style: StylesManager.languageLabel(ColorsManager.primary)
                    .copyWith(
                  fontSize: AppSizes.sp13,
                  fontWeight: FontWeight.w700,
                ),
              ),
            ),
            TextButton(
              onPressed: onRemove,
              child: Text(
                context.tr('service_form_upload_remove'),
                style: StylesManager.languageLabel(ColorsManager.error)
                    .copyWith(
                  fontSize: AppSizes.sp13,
                  fontWeight: FontWeight.w700,
                ),
              ),
            ),
          ],
        ),
      ],
    );
  }
}

class _ServiceTextField extends StatelessWidget {
  const _ServiceTextField({
    required this.hintKey,
    required this.onChanged,
    this.controller,
    this.minLines = 1,
    this.maxLines = 1,
    this.prefixIconAsset,
  });

  final String hintKey;
  final ValueChanged<String> onChanged;
  final TextEditingController? controller;
  final int minLines;
  final int maxLines;
  final String? prefixIconAsset;

  @override
  Widget build(BuildContext context) {
    final colors = context.appColors;
    final isDark = context.isDarkMode;

    return TextField(
      controller: controller,
      minLines: minLines,
      maxLines: maxLines,
      onChanged: onChanged,
      style: StylesManager.subtitleRegular(colors.onSurface)
          .copyWith(fontSize: AppSizes.sp13),
      decoration: InputDecoration(
        hintText: context.displayText(hintKey),
        hintStyle: StylesManager.subtitleRegular(colors.subtitle)
            .copyWith(fontSize: AppSizes.sp13),
        filled: true,
        fillColor: isDark ? colors.surface : ColorsManager.white,
        prefixIcon: prefixIconAsset == null
            ? null
            : Padding(
                padding: EdgeInsetsDirectional.only(start: AppSizes.p12),
                child: AppAssetIcon(
                  prefixIconAsset!,
                  size: AppSizes.sp20,
                  color: colors.subtitle,
                ),
              ),
        prefixIconConstraints: BoxConstraints(
          minWidth: AppSizes.w(40),
          minHeight: AppSizes.w(40),
        ),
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
          borderSide: const BorderSide(color: ColorsManager.primary),
        ),
        contentPadding: EdgeInsets.all(AppSizes.p14),
      ),
    );
  }
}

class _SessionsDropdown extends StatelessWidget {
  const _SessionsDropdown({
    required this.value,
    required this.onChanged,
  });

  final int value;
  final ValueChanged<int> onChanged;

  @override
  Widget build(BuildContext context) {
    final colors = context.appColors;
    final isDark = context.isDarkMode;

    return Container(
      padding: EdgeInsets.symmetric(horizontal: AppSizes.p14),
      decoration: BoxDecoration(
        color: isDark ? colors.surface : ColorsManager.lightGray,
        borderRadius: BorderRadius.circular(AppSizes.r16),
        border: Border.all(color: colors.tileBorder),
      ),
      child: DropdownButtonHideUnderline(
        child: DropdownButton<int>(
          value: value,
          isExpanded: true,
          icon: Icon(
            Icons.keyboard_arrow_down_rounded,
            color: colors.subtitle,
          ),
          items: ServiceRequestCubit.sessionOptions
              .map(
                (n) => DropdownMenuItem(
                  value: n,
                  child: Text(
                    '$n',
                    style: StylesManager.languageLabel(colors.onSurface)
                        .copyWith(fontSize: AppSizes.sp14),
                  ),
                ),
              )
              .toList(),
          onChanged: (v) {
            if (v != null) onChanged(v);
          },
        ),
      ),
    );
  }
}
