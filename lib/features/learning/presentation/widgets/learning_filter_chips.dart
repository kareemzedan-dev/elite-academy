import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';
import 'package:elite_academy/core/utils/app_sizes.dart';
import 'package:elite_academy/core/widgets/app_filter_chip.dart';
import 'package:elite_academy/features/learning/domain/entities/learning_course.dart';

class LearningFilterChips extends StatelessWidget {
  const LearningFilterChips({
    super.key,
    required this.selected,
    required this.onSelected,
  });

  final LearningFilter selected;
  final ValueChanged<LearningFilter> onSelected;

  @override
  Widget build(BuildContext context) {
    const filters = LearningFilter.values;

    return SizedBox(
      height: AppSizes.h(40),
      child: ListView.separated(
        scrollDirection: Axis.horizontal,
        padding: EdgeInsetsDirectional.symmetric(horizontal: AppSizes.p16),
        itemCount: filters.length,
        separatorBuilder: (_, _) => SizedBox(width: AppSizes.p8),
        itemBuilder: (context, index) {
          final filter = filters[index];
          return AppFilterChip(
            label: context.tr(filter.labelKey),
            isSelected: filter == selected,
            onTap: () => onSelected(filter),
          );
        },
      ),
    );
  }
}
