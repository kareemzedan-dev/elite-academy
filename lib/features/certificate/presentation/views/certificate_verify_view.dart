import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:elite_academy/core/extensions/theme_extension.dart';
import 'package:elite_academy/core/theme/colors_manager.dart';
import 'package:elite_academy/core/theme/styles_manager.dart';
import 'package:elite_academy/core/utils/app_sizes.dart';
import 'package:elite_academy/core/widgets/feature_sheet_scaffold.dart';
import 'package:elite_academy/core/widgets/primary_button.dart';
import 'package:elite_academy/features/authentication/presentation/widgets/app_text_field.dart';
import 'package:elite_academy/features/certificate/domain/entities/certificate_verification_entity.dart';
import 'package:elite_academy/features/certificate/domain/usecases/verify_certificate_usecase.dart';
import 'package:elite_academy/features/certificate/presentation/cubits/certificate_verify_cubit.dart';

class CertificateVerifyView extends StatefulWidget {
  const CertificateVerifyView({super.key});

  static const String routeName = '/certificate-verify';

  @override
  State<CertificateVerifyView> createState() => _CertificateVerifyViewState();
}

class _CertificateVerifyViewState extends State<CertificateVerifyView> {
  final _controller = TextEditingController();

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return BlocProvider(
      create: (_) => CertificateVerifyCubit(
        verifyCertificateUseCase: context.read<VerifyCertificateUseCase>(),
      ),
      child: FeatureSheetScaffold(
        title: 'certificate_verify_title'.tr(),
        backStyle: FeatureBackStyle.navy,
        body: BlocBuilder<CertificateVerifyCubit, CertificateVerifyState>(
          builder: (context, state) {
            final colors = context.appColors;
            final isLoading = state is CertificateVerifyLoading;

            return ListView(
              padding: EdgeInsetsDirectional.only(
                start: AppSizes.p20,
                end: AppSizes.p20,
                top: AppSizes.h20,
                bottom: AppSizes.h24,
              ),
              children: [
                Text(
                  'certificate_verify_hint'.tr(),
                  style: StylesManager.subtitleRegular(colors.subtitle)
                      .copyWith(fontSize: AppSizes.sp13),
                ),
                SizedBox(height: AppSizes.h16),
                AppTextField(
                  controller: _controller,
                  hintText: 'certificate_verify_number_hint'.tr(),
                  textInputAction: TextInputAction.done,
                  onChanged: (_) {
                    final cubit = context.read<CertificateVerifyCubit>();
                    if (cubit.state is! CertificateVerifyInitial) {
                      cubit.reset();
                    }
                  },
                ),
                SizedBox(height: AppSizes.h16),
                PrimaryButton(
                  label: 'certificate_verify_action'.tr(),
                  height: AppSizes.h48,
                  isLoading: isLoading,
                  onPressed: isLoading
                      ? null
                      : () => context
                          .read<CertificateVerifyCubit>()
                          .verify(_controller.text),
                ),
                SizedBox(height: AppSizes.h24),
                switch (state) {
                  CertificateVerifyInitial() ||
                  CertificateVerifyLoading() =>
                    const SizedBox.shrink(),
                  CertificateVerifyError(:final failure) => Text(
                      failure.message.tr(),
                      style: StylesManager.subtitleRegular(ColorsManager.error)
                          .copyWith(fontSize: AppSizes.sp13),
                    ),
                  CertificateVerifySuccess(:final result) =>
                    _VerificationResultCard(result: result),
                },
              ],
            );
          },
        ),
      ),
    );
  }
}

class _VerificationResultCard extends StatelessWidget {
  const _VerificationResultCard({required this.result});

  final CertificateVerificationEntity result;

  @override
  Widget build(BuildContext context) {
    final colors = context.appColors;
    final isDark = context.isDarkMode;
    final isValid = result.valid;

    return Container(
      width: double.infinity,
      padding: EdgeInsets.all(AppSizes.p16),
      decoration: BoxDecoration(
        color: isDark ? colors.surface : ColorsManager.white,
        borderRadius: BorderRadius.circular(AppSizes.r16),
        border: Border.all(
          color: (isValid ? ColorsManager.success : ColorsManager.error)
              .withValues(alpha: 0.35),
        ),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            isValid
                ? 'certificate_verify_valid'.tr()
                : 'certificate_verify_invalid'.tr(),
            style: StylesManager.languageLabel(
              isValid ? ColorsManager.success : ColorsManager.error,
            ).copyWith(
              fontSize: AppSizes.sp15,
              fontWeight: FontWeight.w700,
            ),
          ),
          if (isValid) ...[
            SizedBox(height: AppSizes.h12),
            if (result.certificateNumber != null &&
                result.certificateNumber!.isNotEmpty)
              _ResultRow(
                label: 'certificate_verify_number_label'.tr(),
                value: result.certificateNumber!,
              ),
            if (result.studentName != null && result.studentName!.isNotEmpty)
              _ResultRow(
                label: 'certificate_verify_student_label'.tr(),
                value: result.studentName!,
              ),
            if (result.courseTitle != null && result.courseTitle!.isNotEmpty)
              _ResultRow(
                label: 'certificate_verify_course_label'.tr(),
                value: result.courseTitle!,
              ),
            if (result.grade != null)
              _ResultRow(
                label: 'certificate_verify_grade_label'.tr(),
                value: result.grade!.toStringAsFixed(
                  result.grade! % 1 == 0 ? 0 : 1,
                ),
              ),
            if (result.issuedAt != null)
              _ResultRow(
                label: 'certificate_verify_issued_label'.tr(),
                value: _formatDate(result.issuedAt!),
              ),
          ],
        ],
      ),
    );
  }

  String _formatDate(DateTime date) {
    final local = date.toLocal();
    final y = local.year.toString().padLeft(4, '0');
    final m = local.month.toString().padLeft(2, '0');
    final d = local.day.toString().padLeft(2, '0');
    return '$y-$m-$d';
  }
}

class _ResultRow extends StatelessWidget {
  const _ResultRow({required this.label, required this.value});

  final String label;
  final String value;

  @override
  Widget build(BuildContext context) {
    final colors = context.appColors;
    return Padding(
      padding: EdgeInsets.only(bottom: AppSizes.h8),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Expanded(
            flex: 2,
            child: Text(
              label,
              style: StylesManager.subtitleRegular(colors.subtitle)
                  .copyWith(fontSize: AppSizes.sp12),
            ),
          ),
          Expanded(
            flex: 3,
            child: Text(
              value,
              style: StylesManager.languageLabel(colors.onSurface).copyWith(
                fontSize: AppSizes.sp12,
                fontWeight: FontWeight.w600,
              ),
            ),
          ),
        ],
      ),
    );
  }
}
