import 'package:material_ui/material_ui.dart';

import 'app_colors.dart';

class AppTheme {
  const AppTheme._();

  static ThemeData get light => _build(KuinPalette.light, Brightness.light);
  static ThemeData get dark => _build(KuinPalette.dark, Brightness.dark);

  static ThemeData _build(KuinPalette p, Brightness brightness) {
    final scheme = ColorScheme(
      brightness: brightness,
      primary: p.brandPrimary,
      onPrimary: p.onPrimary,
      secondary: p.accentBrass,
      onSecondary: p.onPrimary,
      error: p.wrong,
      onError: p.onPrimary,
      surface: p.bgSurface,
      onSurface: p.textPrimary,
      onSurfaceVariant: p.textSecondary,
      outline: p.borderSubtle,
    );
    return ThemeData(
      useMaterial3: true,
      brightness: brightness,
      colorScheme: scheme,
      scaffoldBackgroundColor: p.bgGround,
      extensions: [p],
      appBarTheme: AppBarTheme(
        backgroundColor: Colors.transparent,
        elevation: 0,
        centerTitle: true,
        foregroundColor: p.textPrimary,
      ),
      dialogTheme: DialogThemeData(
        backgroundColor: p.bgSurface,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
      ),
      bottomSheetTheme: BottomSheetThemeData(
        backgroundColor: p.bgSurface,
        modalBackgroundColor: p.bgSurface,
      ),
    );
  }
}
