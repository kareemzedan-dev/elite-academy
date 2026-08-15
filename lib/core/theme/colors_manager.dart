import 'package:flutter/material.dart';

class ColorsManager {
  ColorsManager._();

  // Brand
  static const Color primary = Color(0xFF1D2D40);
  static const Color primaryDark = Color(0xFF121820);
  /// Primary at ~10% opacity (selection / soft info fills).
  static const Color primary10 = Color(0x1A1D2D40);
  static const Color accent = Color(0xFFC9A04E);
  static const Color accentDark = Color(0xFFD4B06A);

  // Neutrals
  static const Color white = Color(0xFFFFFFFF);
  static const Color black = Color(0xFF000000);
  static const Color gray = Color(0xFF9A9A9A);
  static const Color grayDark = Color(0xFFA8A8A8);
  static const Color lightGray = Color(0xFFF2F4F7);
  static const Color stroke = Color(0xFFE6E8EC);
  static const Color strokeDark = Color(0xFF3A4254);
  static const Color handle = Color(0xFFD8D8D8);
  static const Color handleDark = Color(0xFF4A5264);

  // Surfaces
  static const Color background = Color(0xFFF5F6F8);
  static const Color backgroundDark = Color(0xFF121820);
  static const Color surface = Color(0xFFFFFFFF);
  static const Color surfaceDark = Color(0xFF1E2636);
  static const Color sheet = Color(0xFFFFFFFF);
  static const Color sheetDark = Color(0xFF252D3D);

  // Selection
  static const Color selectedTile = Color(0xFFF0F2F5);
  static const Color selectedTileDark = Color(0xFF2A3448);
  static const Color unselectedTile = Color(0xFFFFFFFF);
  static const Color unselectedTileDark = Color(0xFF1E2636);

  // Auth / status
  static const Color error = Color(0xFFE53935);
  static const Color success = Color(0xFF22C55E);
  static const Color successSoft = Color(0xFFDCFCE7);
  static const Color fieldFill = Color(0xFFF7F8FA);
  static const Color fieldFillDark = Color(0xFF2A3140);
  static const Color otpActiveFill = Color(0xFFF5F0E6);
  static const Color otpActiveBorder = Color(0xFFB8956C);

  static const Color transparent = Colors.transparent;
  static const Color shadow = Color(0x1A000000);
}
