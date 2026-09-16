import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';
import 'package:elite_academy/core/extensions/theme_extension.dart';
import 'package:elite_academy/core/theme/colors_manager.dart';
import 'package:elite_academy/core/theme/styles_manager.dart';
import 'package:elite_academy/core/utils/app_sizes.dart';
import 'package:elite_academy/core/widgets/sheet_drag_handle.dart';
import 'package:elite_academy/features/authentication/domain/entities/phone_country.dart';
import 'package:elite_academy/features/authentication/presentation/widgets/phone_country_flag.dart';

class PhoneCountryPickerSheet extends StatefulWidget {
  const PhoneCountryPickerSheet({
    super.key,
    required this.selected,
  });

  final PhoneCountry selected;

  static Future<PhoneCountry?> show(
    BuildContext context, {
    required PhoneCountry selected,
  }) {
    return showModalBottomSheet<PhoneCountry>(
      context: context,
      isScrollControlled: true,
      backgroundColor: ColorsManager.transparent,
      builder: (ctx) => Padding(
        padding: EdgeInsets.only(bottom: MediaQuery.viewInsetsOf(ctx).bottom),
        child: PhoneCountryPickerSheet(selected: selected),
      ),
    );
  }

  @override
  State<PhoneCountryPickerSheet> createState() =>
      _PhoneCountryPickerSheetState();
}

class _PhoneCountryPickerSheetState extends State<PhoneCountryPickerSheet> {
  final _query = TextEditingController();

  @override
  void dispose() {
    _query.dispose();
    super.dispose();
  }

  List<PhoneCountry> get _filtered {
    final q = _query.text.trim().toLowerCase();
    if (q.isEmpty) return PhoneCountry.countries;
    return PhoneCountry.countries.where((country) {
      return country.nameAr.contains(_query.text.trim()) ||
          country.nameEn.toLowerCase().contains(q) ||
          country.dialCode.contains(q) ||
          country.iso.toLowerCase().contains(q);
    }).toList();
  }

  String _name(PhoneCountry country) {
    if (country.isJordan) return 'phone_country_jordan'.tr();
    return context.locale.languageCode == 'ar' ? country.nameAr : country.nameEn;
  }

  @override
  Widget build(BuildContext context) {
    final colors = context.appColors;
    final isDark = context.isDarkMode;
    final height = MediaQuery.sizeOf(context).height * 0.72;

    return Container(
      height: height,
      width: double.infinity,
      decoration: BoxDecoration(
        color: colors.sheet,
        borderRadius: BorderRadius.vertical(top: Radius.circular(AppSizes.r32)),
      ),
      child: SafeArea(
        top: false,
        child: Column(
          children: [
            Padding(
              padding: EdgeInsetsDirectional.only(
                start: AppSizes.p24,
                end: AppSizes.p24,
                top: AppSizes.p12,
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  const SheetDragHandle(),
                  SizedBox(height: AppSizes.h16),
                  Text(
                    'phone_country_title'.tr(),
                    textAlign: TextAlign.center,
                    style: StylesManager.languageLabel(colors.onSurface).copyWith(
                      fontSize: AppSizes.sp18,
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                  SizedBox(height: AppSizes.h16),
                  TextField(
                    controller: _query,
                    onChanged: (_) => setState(() {}),
                    decoration: InputDecoration(
                      hintText: 'phone_country_search_hint'.tr(),
                      hintStyle: StylesManager.subtitleRegular(colors.subtitle),
                      filled: true,
                      fillColor: isDark
                          ? ColorsManager.fieldFillDark
                          : ColorsManager.fieldFill,
                      prefixIcon: Icon(
                        Icons.search,
                        color: colors.subtitle,
                        size: AppSizes.sp20,
                      ),
                      contentPadding: EdgeInsets.symmetric(
                        horizontal: AppSizes.p16,
                        vertical: AppSizes.p12,
                      ),
                      enabledBorder: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(AppSizes.rFull),
                        borderSide: BorderSide(color: colors.divider),
                      ),
                      focusedBorder: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(AppSizes.rFull),
                        borderSide: BorderSide(color: colors.buttonBackground),
                      ),
                    ),
                  ),
                  SizedBox(height: AppSizes.h8),
                ],
              ),
            ),
            Expanded(
              child: ListView.separated(
                padding: EdgeInsetsDirectional.only(
                  start: AppSizes.p16,
                  end: AppSizes.p16,
                  bottom: AppSizes.p24,
                ),
                itemCount: _filtered.length,
                separatorBuilder: (_, _) => Divider(
                  height: AppSizes.h(1),
                  color: colors.divider,
                ),
                itemBuilder: (context, index) {
                  final country = _filtered[index];
                  final selected = country.iso == widget.selected.iso &&
                      country.dialCode == widget.selected.dialCode;
                  return ListTile(
                    onTap: () => Navigator.of(context).pop(country),
                    leading: PhoneCountryFlag(country: country),
                    title: Text(
                      _name(country),
                      style: StylesManager.languageLabel(colors.onSurface)
                          .copyWith(
                        fontWeight:
                            selected ? FontWeight.w700 : FontWeight.w500,
                        fontSize: AppSizes.sp14,
                      ),
                    ),
                    trailing: Text(
                      country.dialCode,
                      style: StylesManager.subtitleRegular(colors.subtitle)
                          .copyWith(fontSize: AppSizes.sp14),
                    ),
                    selected: selected,
                    selectedTileColor: ColorsManager.primary10,
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(AppSizes.r12),
                    ),
                  );
                },
              ),
            ),
          ],
        ),
      ),
    );
  }
}
