import 'package:material_ui/material_ui.dart';

import '../../core/theme/app_colors.dart';

enum KuinButtonStyle { primary, gold, outline }

/// Tombol utama berbentuk pil.
class KuinButton extends StatelessWidget {
  const KuinButton({
    super.key,
    required this.label,
    required this.onPressed,
    this.icon,
    this.style = KuinButtonStyle.primary,
  });

  final String label;
  final VoidCallback? onPressed;
  final IconData? icon;
  final KuinButtonStyle style;

  @override
  Widget build(BuildContext context) {
    final p = context.palette;
    final (Color bg, Color fg, Color? border) = switch (style) {
      KuinButtonStyle.primary => (p.brandPrimary, p.onPrimary, null),
      KuinButtonStyle.gold => (p.locked, p.onLocked, null),
      KuinButtonStyle.outline => (p.bgSurface, p.textPrimary, p.borderSubtle),
    };
    return SizedBox(
      width: double.infinity,
      height: 52,
      child: ElevatedButton.icon(
        onPressed: onPressed,
        icon: icon == null ? const SizedBox.shrink() : Icon(icon, size: 22),
        label: Text(
          label,
          style: const TextStyle(fontSize: 16, fontWeight: FontWeight.w700),
        ),
        style: ElevatedButton.styleFrom(
          backgroundColor: bg,
          foregroundColor: fg,
          disabledBackgroundColor: p.bgSurfaceAlt,
          elevation: style == KuinButtonStyle.outline ? 0 : 2,
          shape: StadiumBorder(
            side: border == null
                ? BorderSide.none
                : BorderSide(color: border, width: 1.5),
          ),
        ),
      ),
    );
  }
}
