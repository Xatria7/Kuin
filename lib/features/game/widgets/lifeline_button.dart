import 'package:material_ui/material_ui.dart';

import '../../../core/theme/app_colors.dart';

/// Tombol bantuan bulat bergaris emas. Setelah dipakai: abu-abu + silang.
class LifelineButton extends StatelessWidget {
  const LifelineButton({
    super.key,
    required this.label,
    required this.icon,
    required this.used,
    required this.onTap,
  });

  final String label;
  final IconData icon;
  final bool used;

  /// null = tidak bisa dipakai saat ini.
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    final p = context.palette;
    final enabled = !used && onTap != null;
    final color = used ? p.textSecondary.withValues(alpha: 0.5) : p.accentBrass;
    return Semantics(
      button: true,
      enabled: enabled,
      label: used ? '$label, sudah dipakai' : label,
      child: GestureDetector(
        behavior: HitTestBehavior.opaque,
        onTap: enabled ? onTap : null,
        child: SizedBox(
          width: 64,
          height: 64,
          child: Stack(
            alignment: Alignment.center,
            children: [
              Container(
                width: 56,
                height: 56,
                decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  color: p.bgSurface,
                  border: Border.all(color: color, width: 2.5),
                ),
                alignment: Alignment.center,
                child: icon == Icons.percent
                    ? Text(
                        label,
                        style: TextStyle(
                          fontWeight: FontWeight.w800,
                          fontSize: 14,
                          color: color,
                        ),
                      )
                    : Icon(icon, color: color, size: 26),
              ),
              if (used) Icon(Icons.close, color: p.wrong, size: 52),
              if (!used && !enabled)
                Container(
                  width: 56,
                  height: 56,
                  decoration: BoxDecoration(
                    shape: BoxShape.circle,
                    color: p.bgGround.withValues(alpha: 0.5),
                  ),
                ),
            ],
          ),
        ),
      ),
    );
  }
}
