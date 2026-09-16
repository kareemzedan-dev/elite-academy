import 'package:flutter/material.dart';
import 'package:elite_academy/core/theme/colors_manager.dart';

/// Standard pull-to-refresh wrapper. [child] must be a scrollable that can
/// overscroll (use [AlwaysScrollableScrollPhysics] on short/empty lists).
class AppPullRefresh extends StatelessWidget {
  const AppPullRefresh({
    super.key,
    required this.onRefresh,
    required this.child,
  });

  final Future<void> Function() onRefresh;
  final Widget child;

  /// For empty/error screens that are not already scrollable.
  static Widget fill({
    required Future<void> Function() onRefresh,
    required Widget child,
  }) {
    return RefreshIndicator(
      color: ColorsManager.primary,
      onRefresh: onRefresh,
      child: CustomScrollView(
        physics: const AlwaysScrollableScrollPhysics(),
        slivers: [
          SliverFillRemaining(
            hasScrollBody: false,
            child: child,
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return RefreshIndicator(
      color: ColorsManager.primary,
      onRefresh: onRefresh,
      child: child,
    );
  }
}
