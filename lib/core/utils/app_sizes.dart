import 'package:flutter/material.dart';

class AppSizes {
  AppSizes._();

  static late MediaQueryData _mediaQuery;
  static late double screenWidth;
  static late double screenHeight;
  static late double shortestSide;
  static late double scaleFactor;

  static void init(BuildContext context) {
    _mediaQuery = MediaQuery.of(context);
    screenWidth = _mediaQuery.size.width;
    screenHeight = _mediaQuery.size.height;
    shortestSide = _mediaQuery.size.shortestSide;

    // Phones: same 390-based scale as before (portrait-only).
    // Tablets: scale from shortest side so landscape does not inflate like a
    // stretched phone.
    if (shortestSide < 600) {
      scaleFactor = screenWidth / 390;
    } else if (shortestSide < 1100) {
      scaleFactor = (shortestSide / 768).clamp(1.0, 1.2);
    } else {
      scaleFactor = (shortestSide / 1024).clamp(1.0, 1.25);
    }
  }

  static double w(double size) => size * scaleFactor;

  static double h(double size) => size * scaleFactor;

  static double sp(double size) => size * scaleFactor;

  static double r(double size) => size * scaleFactor;

  // Paddings
  static double get p4 => w(4);
  static double get p6 => w(6);
  static double get p8 => w(8);
  static double get p10 => w(10);
  static double get p12 => w(12);
  static double get p14 => w(14);
  static double get p16 => w(16);
  static double get p18 => w(18);
  static double get p20 => w(20);
  static double get p24 => w(24);
  static double get p28 => w(28);
  static double get p32 => w(32);

  // Font sizes
  static double get sp10 => sp(10);
  static double get sp11 => sp(11);
  static double get sp12 => sp(12);
  static double get sp13 => sp(13);
  static double get sp14 => sp(14);
  static double get sp15 => sp(15);
  static double get sp16 => sp(16);
  static double get sp18 => sp(18);
  static double get sp20 => sp(20);
  static double get sp22 => sp(22);
  static double get sp24 => sp(24);
  static double get sp28 => sp(28);
  static double get sp32 => sp(32);
  static double get sp36 => sp(36);

  // Radius
  static double get r8 => r(8);
  static double get r12 => r(12);
  static double get r16 => r(16);
  static double get r20 => r(20);
  static double get r24 => r(24);
  static double get r28 => r(28);
  static double get r32 => r(32);
  static double get rFull => r(100);

  // Heights
  static double get h4 => h(4);
  static double get h6 => h(6);
  static double get h8 => h(8);
  static double get h10 => h(10);
  static double get h12 => h(12);
  static double get h14 => h(14);
  static double get h16 => h(16);
  static double get h20 => h(20);
  static double get h22 => h(22);
  static double get h24 => h(24);
  static double get h28 => h(28);
  static double get h32 => h(32);
  static double get h40 => h(40);
  static double get h48 => h(48);
  static double get h56 => h(56);
  static double get h64 => h(64);

  // Widths
  static double get w2 => w(2);
  static double get w12 => w(12);
  static double get w16 => w(16);
  static double get w20 => w(20);
  static double get w24 => w(24);
  static double get w28 => w(28);
  static double get w32 => w(32);
  static double get w36 => w(36);
  static double get w40 => w(40);
  static double get w48 => w(48);
  static double get w56 => w(56);
  static double get w72 => w(72);
  static double get w88 => w(88);

  // Icon display sizes (shared; keep assets at original resolution)
  /// Text-field trailing/leading icons (email, password, phone, profile).
  static double get iconField => sp(16);

  /// Compact actions (button leading icons, visibility toggle).
  static double get iconAction => sp(18);

  /// Circular chip controls (e.g. email edit).
  static double get iconChip => sp(22);

  /// Feature illustrations on auth screens (OTP header, new password).
  static double get iconFeature => sp(40);

  static bool get isMobile => shortestSide < 600;
  static bool get isTablet => shortestSide >= 600 && shortestSide < 1100;
  static bool get isDesktop => shortestSide >= 1100;
  static bool get isLandscape => screenWidth > screenHeight;

  /// Phone: full width. Tablet: readable column that still uses extra space.
  static double get maxContentWidth {
    if (isMobile) return double.infinity;
    if (isLandscape) return 840;
    return 720;
  }

  static int get courseGridCrossAxisCount {
    if (isMobile) return 2;
    if (isLandscape) return 4;
    return 3;
  }

  static int get categoryGridCrossAxisCount {
    if (isMobile) return 3;
    if (isLandscape) return 5;
    return 4;
  }
}
