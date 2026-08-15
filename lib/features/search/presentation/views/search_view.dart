import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:elite_academy/core/extensions/theme_extension.dart';
import 'package:elite_academy/core/utils/app_sizes.dart';
import 'package:elite_academy/core/widgets/primary_button.dart';
import 'package:elite_academy/features/catalog/domain/catalog_demo_data.dart';
import 'package:elite_academy/features/catalog/presentation/views/category_courses_view.dart';
import 'package:elite_academy/features/home/domain/entities/category_item.dart';
import 'package:elite_academy/features/search/presentation/view_models/search_view_model.dart';
import 'package:elite_academy/features/search/presentation/widgets/search_widgets.dart';

class SearchView extends StatelessWidget {
  const SearchView({super.key, this.initialQuery = ''});

  static const String routeName = '/search';

  final String initialQuery;

  @override
  Widget build(BuildContext context) {
    return ChangeNotifierProvider(
      create: (_) => SearchViewModel(initialQuery: initialQuery),
      child: const _SearchBody(),
    );
  }
}

class _SearchBody extends StatelessWidget {
  const _SearchBody();

  @override
  Widget build(BuildContext context) {
    AppSizes.init(context);
    final colors = context.appColors;
    final vm = context.watch<SearchViewModel>();
    final suggestions = vm.suggestions;

    return Scaffold(
      backgroundColor: colors.sheet,
      resizeToAvoidBottomInset: true,
      body: SafeArea(
        child: Column(
          children: [
            SizedBox(height: AppSizes.h8),
            Center(
              child: Container(
                width: AppSizes.w(40),
                height: AppSizes.h(4),
                decoration: BoxDecoration(
                  color: colors.handle,
                  borderRadius: BorderRadius.circular(AppSizes.rFull),
                ),
              ),
            ),
            SearchHeaderBar(
              controller: vm.controller,
              onCancel: () => Navigator.of(context).maybePop(),
              onClear: vm.clear,
            ),
            Expanded(
              child: suggestions.isEmpty
                  ? const SizedBox.shrink()
                  : ListView.separated(
                      itemCount: suggestions.length,
                      separatorBuilder: (context, index) => Divider(
                        height: 1,
                        indent: AppSizes.p16,
                        endIndent: AppSizes.p16,
                        color: colors.divider.withValues(alpha: 0.7),
                      ),
                      itemBuilder: (context, index) {
                        final key = suggestions[index];
                        return SearchSuggestionTile(
                          labelKey: key,
                          query: vm.query,
                          onTap: () => _openResults(context, vm.query),
                          onFill: () {
                            vm.applySuggestion(context.tr(key));
                          },
                        );
                      },
                    ),
            ),
            if (vm.hasQuery)
              Padding(
                padding: EdgeInsetsDirectional.only(
                  start: AppSizes.p16,
                  end: AppSizes.p16,
                  bottom: AppSizes.h16,
                  top: AppSizes.h8,
                ),
                child: PrimaryButton(
                  label: context.tr('search_view_results'),
                  onPressed: () => _openResults(context, vm.query),
                ),
              ),
          ],
        ),
      ),
    );
  }

  void _openResults(BuildContext context, String query) {
    final design = CatalogDemoData.categories.firstWhere(
      (c) => c.id == 'design',
      orElse: () => CatalogDemoData.categories.first,
    );
    Navigator.of(context).push(
      MaterialPageRoute<void>(
        builder: (_) => CategoryCoursesView(
          category: CategoryItem(
            id: design.id,
            titleKey: design.titleKey,
            courseCount: design.courseCount,
            accentColor: design.accentColor,
            iconAsset: design.iconAsset,
            iconData: design.iconData,
          ),
          initialQuery: query,
        ),
      ),
    );
  }
}
