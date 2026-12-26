import 'package:material_ui/material_ui.dart';

/// Token warna Kuin (mode terang & gelap). Satu-satunya tempat hex ditulis.
@immutable
class KuinPalette extends ThemeExtension<KuinPalette> {
  const KuinPalette({
    required this.bgGround,
    required this.bgSurface,
    required this.bgSurfaceAlt,
    required this.brandPrimary,
    required this.brandPrimarySoft,
    required this.onPrimary,
    required this.accentBrass,
    required this.accentBrassSoft,
    required this.textPrimary,
    required this.textSecondary,
    required this.borderSubtle,
    required this.correct,
    required this.correctBg,
    required this.wrong,
    required this.wrongBg,
    required this.locked,
    required this.onLocked,
    required this.warning,
  });

  final Color bgGround;
  final Color bgSurface;
  final Color bgSurfaceAlt;
  final Color brandPrimary;
  final Color brandPrimarySoft;
  final Color onPrimary;
  final Color accentBrass;
  final Color accentBrassSoft;
  final Color textPrimary;
  final Color textSecondary;
  final Color borderSubtle;
  final Color correct;
  final Color correctBg;
  final Color wrong;
  final Color wrongBg;

  /// Jawaban dipilih/dikunci (oranye khas Millionaire).
  final Color locked;
  final Color onLocked;

  /// Timer ≤ 10 detik.
  final Color warning;

  static const light = KuinPalette(
    bgGround: Color(0xFFF7F4EC),
    bgSurface: Color(0xFFFFFFFF),
    bgSurfaceAlt: Color(0xFFEFECE2),
    brandPrimary: Color(0xFF0F5C46),
    brandPrimarySoft: Color(0xFFE3F0EB),
    onPrimary: Color(0xFFFFFFFF),
    accentBrass: Color(0xFF8F5C07),
    accentBrassSoft: Color(0xFFFBF3E2),
    textPrimary: Color(0xFF16201D),
    textSecondary: Color(0xFF52615C),
    borderSubtle: Color(0xFFDED8C8),
    correct: Color(0xFF16794F),
    correctBg: Color(0xFFE5F5EC),
    wrong: Color(0xFFC23B3B),
    wrongBg: Color(0xFFFCEAEA),
    locked: Color(0xFFF2A541),
    onLocked: Color(0xFF16201D),
    warning: Color(0xFFD99B1E),
  );

  static const dark = KuinPalette(
    bgGround: Color(0xFF111916),
    bgSurface: Color(0xFF1A2521),
    bgSurfaceAlt: Color(0xFF22302B),
    brandPrimary: Color(0xFF2CA580),
    brandPrimarySoft: Color(0xFF18362D),
    onPrimary: Color(0xFF0D1613),
    accentBrass: Color(0xFFE5A93B),
    accentBrassSoft: Color(0xFF2E2616),
    textPrimary: Color(0xFFF1EFE8),
    textSecondary: Color(0xFFA3B1AC),
    borderSubtle: Color(0xFF2B3B35),
    correct: Color(0xFF38C186),
    correctBg: Color(0xFF153528),
    wrong: Color(0xFFEE6B6B),
    wrongBg: Color(0xFF3A1D1D),
    locked: Color(0xFFF2A541),
    onLocked: Color(0xFF16201D),
    warning: Color(0xFFFFC53D),
  );

  @override
  KuinPalette copyWith() => this;

  @override
  KuinPalette lerp(ThemeExtension<KuinPalette>? other, double t) {
    if (other is! KuinPalette) return this;
    return t < 0.5 ? this : other;
  }
}

extension KuinPaletteContext on BuildContext {
  KuinPalette get palette =>
      Theme.of(this).extension<KuinPalette>() ?? KuinPalette.light;
}
