import 'package:material_ui/material_ui.dart';

import '../../core/theme/app_colors.dart';

/// 8 avatar bawaan profil lokal (FR-01).
class ProfileAvatars {
  const ProfileAvatars._();

  static const int count = 8;

  static const List<IconData> icons = [
    Icons.school_rounded,
    Icons.auto_stories_rounded,
    Icons.mosque_rounded,
    Icons.emoji_events_rounded,
    Icons.psychology_rounded,
    Icons.lightbulb_rounded,
    Icons.rocket_launch_rounded,
    Icons.volunteer_activism_rounded,
  ];

  static const List<String> labels = [
    'Wisudawan',
    'Kutu Buku',
    'Anak Masjid',
    'Juara',
    'Pemikir',
    'Inovator',
    'Ambis',
    'Aktivis',
  ];

  static IconData iconFor(int index) => icons[index % icons.length];
  static String labelFor(int index) => labels[index % labels.length];
}

class AvatarBadge extends StatelessWidget {
  const AvatarBadge({
    super.key,
    required this.index,
    this.size = 44,
    this.selected = false,
  });

  final int index;
  final double size;
  final bool selected;

  @override
  Widget build(BuildContext context) {
    final p = context.palette;
    final useBrass = index.isOdd;
    final bg = useBrass ? p.accentBrassSoft : p.brandPrimarySoft;
    final fg = useBrass ? p.accentBrass : p.brandPrimary;

    return Container(
      width: size,
      height: size,
      decoration: BoxDecoration(
        color: bg,
        shape: BoxShape.circle,
        border: Border.all(
          color: selected ? p.accentBrass : p.borderSubtle,
          width: selected ? 2.5 : 1.2,
        ),
      ),
      child: Icon(
        ProfileAvatars.iconFor(index),
        size: size * 0.54,
        color: fg,
      ),
    );
  }
}
