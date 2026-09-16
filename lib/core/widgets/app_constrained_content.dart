import 'package:flutter/material.dart';
import 'package:elite_academy/core/utils/app_sizes.dart';

/// Centers content and caps width on tablet/desktop. Phones stay full-width.
class AppConstrainedContent extends StatelessWidget {
  const AppConstrainedContent({super.key, required this.child});

  final Widget child;

  @override
  Widget build(BuildContext context) {
    return Align(
      alignment: Alignment.topCenter,
      child: ConstrainedBox(
        constraints: BoxConstraints(maxWidth: AppSizes.maxContentWidth),
        child: SizedBox(width: double.infinity, child: child),
      ),
    );
  }
}
