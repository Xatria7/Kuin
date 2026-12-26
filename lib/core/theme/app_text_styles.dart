import 'package:material_ui/material_ui.dart';

import 'app_colors.dart';

/// Gaya teks (design.md §A3). Font memakai font sistem selama aset font
/// (Cinzel/Poppins) belum dibundel di `assets/fonts/`.
class AppTextStyles {
  const AppTextStyles._();

  static const String _displayFamily = 'serif';

  static TextStyle display(BuildContext c, {double size = 32}) => TextStyle(
        fontFamily: _displayFamily,
        fontSize: size,
        fontWeight: FontWeight.w800,
        color: c.palette.brandPrimary,
      );

  static TextStyle title(BuildContext c) => TextStyle(
        fontSize: 20,
        fontWeight: FontWeight.w600,
        color: c.palette.textPrimary,
      );

  static TextStyle question(BuildContext c) => TextStyle(
        fontSize: 18,
        fontWeight: FontWeight.w500,
        height: 1.35,
        color: c.palette.textPrimary,
      );

  static TextStyle answer(BuildContext c) => TextStyle(
        fontSize: 16,
        fontWeight: FontWeight.w500,
        color: c.palette.textPrimary,
      );

  static TextStyle body(BuildContext c) => TextStyle(
        fontSize: 14,
        height: 1.4,
        color: c.palette.textSecondary,
      );

  static TextStyle label(BuildContext c) => TextStyle(
        fontSize: 12,
        fontWeight: FontWeight.w700,
        letterSpacing: 0.6,
        color: c.palette.brandPrimary,
      );
}
