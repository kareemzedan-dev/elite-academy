import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:elite_academy/core/extensions/theme_extension.dart';
import 'package:elite_academy/core/theme/colors_manager.dart';
import 'package:elite_academy/core/theme/styles_manager.dart';
import 'package:elite_academy/core/utils/app_sizes.dart';
import 'package:elite_academy/core/widgets/app_icon.dart';
import 'package:elite_academy/features/notifications/presentation/view_models/notifications_view_model.dart';
import 'package:elite_academy/features/notifications/presentation/widgets/notification_filter_chips.dart';
import 'package:elite_academy/features/notifications/presentation/widgets/notification_list_tile.dart';
import 'package:elite_academy/features/notifications/presentation/widgets/notifications_empty_state.dart';

class NotificationsView extends StatelessWidget {
  const NotificationsView({super.key});

  static const String routeName = '/notifications';

  @override
  Widget build(BuildContext context) {
    return ChangeNotifierProvider(
      create: (_) => NotificationsViewModel(),
      child: const _NotificationsBody(),
    );
  }
}

class _NotificationsBody extends StatelessWidget {
  const _NotificationsBody();

  @override
  Widget build(BuildContext context) {
    AppSizes.init(context);
    final colors = context.appColors;
    final vm = context.watch<NotificationsViewModel>();
    final items = vm.filteredItems;

    return Scaffold(
      backgroundColor: colors.scaffoldBackground,
      body: Column(
        children: [
          ColoredBox(
            color: colors.scaffoldBackground,
            child: SafeArea(
              bottom: false,
              child: SizedBox(
                height: AppSizes.h(56),
                width: double.infinity,
                child: Padding(
                  padding: EdgeInsets.symmetric(horizontal: AppSizes.p16),
                  child: Row(
                    children: [
                      _NotificationsBackButton(
                        onPressed: () => Navigator.of(context).maybePop(),
                      ),
                      Expanded(
                        child: Text(
                          context.tr('notifications_title'),
                          textAlign: TextAlign.center,
                          style: StylesManager.titleBold(
                            ColorsManager.white,
                          ).copyWith(fontSize: AppSizes.sp18),
                        ),
                      ),
                      SizedBox(width: AppSizes.w40),
                    ],
                  ),
                ),
              ),
            ),
          ),
          Expanded(
            child: Container(
              width: double.infinity,
              decoration: BoxDecoration(
                color: colors.sheet,
                borderRadius: BorderRadius.vertical(
                  top: Radius.circular(AppSizes.r32),
                ),
              ),
              child: Column(
                children: [
                  SizedBox(height: AppSizes.h16),
                  NotificationFilterChips(
                    selected: vm.selectedCategory,
                    onSelected: vm.selectCategory,
                  ),
                  SizedBox(height: AppSizes.h8),
                  Expanded(
                    child: vm.isEmpty
                        ? const NotificationsEmptyState()
                        : ListView.separated(
                            padding: EdgeInsets.only(
                              top: AppSizes.h8,
                              bottom: AppSizes.h24,
                            ),
                            itemCount: items.length,
                            separatorBuilder: (context, index) => Divider(
                              height: 1,
                              thickness: 1,
                              indent: AppSizes.p16,
                              endIndent: AppSizes.p16,
                              color: colors.divider.withValues(alpha: 0.6),
                            ),
                            itemBuilder: (context, index) {
                              return NotificationListTile(item: items[index]);
                            },
                          ),
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _NotificationsBackButton extends StatelessWidget {
  const _NotificationsBackButton({required this.onPressed});

  final VoidCallback onPressed;

  @override
  Widget build(BuildContext context) {
    final colors = context.appColors;
    final isDark = context.isDarkMode;

    return Material(
      color: isDark
          ? colors.surface
          : colors.buttonBackground.withValues(alpha: 0.9),
      shape: CircleBorder(
        side: BorderSide(
          color: ColorsManager.white.withValues(alpha: 0.35),
          width: AppSizes.w(1),
        ),
      ),
      clipBehavior: Clip.antiAlias,
      child: InkWell(
        onTap: onPressed,
        child: SizedBox(
          width: AppSizes.w40,
          height: AppSizes.w40,
          child: AppBackIcon(
            color: isDark ? colors.onSurface : ColorsManager.white,
            size: AppSizes.sp22,
          ),
        ),
      ),
    );
  }
}
