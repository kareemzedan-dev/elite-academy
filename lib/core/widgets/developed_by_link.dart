import 'package:flutter/material.dart';
import 'package:url_launcher/url_launcher.dart';

/// Opens [https://believe-agency.net/] in the device browser.
class DevelopedByLink extends StatelessWidget {
  const DevelopedByLink({super.key, required this.child, this.borderRadius});

  static final Uri website = Uri.parse('https://believe-agency.net/');

  final Widget child;
  final BorderRadius? borderRadius;

  static Future<void> open() async {
    await launchUrl(website, mode: LaunchMode.externalApplication);
  }

  @override
  Widget build(BuildContext context) {
    return MouseRegion(
      cursor: SystemMouseCursors.click,
      child: Material(
        type: MaterialType.transparency,
        child: InkWell(
          onTap: open,
          borderRadius: borderRadius ?? BorderRadius.circular(999),
          child: child,
        ),
      ),
    );
  }
}
