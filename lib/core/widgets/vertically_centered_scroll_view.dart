import 'package:flutter/material.dart';

/// Centers [child] vertically when the viewport is taller than the content.
/// If the content is taller, the view scrolls and does not overflow.
///
/// Optional [top] / [bottom] stay at the edges (handle, primary actions)
/// while leftover space is split equally above and below [child].
class VerticallyCenteredScrollView extends StatelessWidget {
  const VerticallyCenteredScrollView({
    super.key,
    required this.child,
    this.top,
    this.bottom,
    this.padding,
    this.physics,
  });

  final Widget child;
  final Widget? top;
  final Widget? bottom;
  final EdgeInsetsGeometry? padding;
  final ScrollPhysics? physics;

  @override
  Widget build(BuildContext context) {
    return LayoutBuilder(
      builder: (context, constraints) {
        final resolvedPadding =
            padding?.resolve(Directionality.of(context)) ?? EdgeInsets.zero;
        final minHeight =
            (constraints.maxHeight - resolvedPadding.vertical).clamp(
          0.0,
          double.infinity,
        );

        return SingleChildScrollView(
          physics: physics ??
              const BouncingScrollPhysics(
                parent: AlwaysScrollableScrollPhysics(),
              ),
          padding: padding,
          child: ConstrainedBox(
            constraints: BoxConstraints(minHeight: minHeight),
            child: IntrinsicHeight(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  if (top != null) top!,
                  const Spacer(),
                  child,
                  const Spacer(),
                  if (bottom != null) bottom!,
                ],
              ),
            ),
          ),
        );
      },
    );
  }
}
