import 'dart:async';

import 'package:flutter_animate/flutter_animate.dart';
import 'package:material_ui/material_ui.dart';

import '../../../core/constants/anim_durations.dart';
import '../../../core/constants/strings.dart';
import '../../../core/theme/app_colors.dart';
import '../../../core/theme/app_text_styles.dart';
import '../../../shared/widgets/kuin_button.dart';
import '../game_state.dart';

/// Pilih siapa yang ditelepon (Dosen/Senior). Mengembalikan pilihan atau null.
Future<PhoneContact?> showPhoneContactPicker(BuildContext context) {
  return showModalBottomSheet<PhoneContact>(
    context: context,
    builder: (ctx) {
      final p = ctx.palette;
      return SafeArea(
        child: Padding(
          padding: const EdgeInsets.fromLTRB(20, 20, 20, 24),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(Strings.pickWhoToCall, style: AppTextStyles.title(ctx)),
              const SizedBox(height: 12),
              _ContactTile(
                icon: Icons.school,
                title: Strings.callDosen,
                subtitle: Strings.callDosenDesc,
                color: p.brandPrimary,
                onTap: () => Navigator.pop(ctx, PhoneContact.dosen),
              ),
              const SizedBox(height: 8),
              _ContactTile(
                icon: Icons.person,
                title: Strings.callSenior,
                subtitle: Strings.callSeniorDesc,
                color: p.accentBrass,
                onTap: () => Navigator.pop(ctx, PhoneContact.senior),
              ),
            ],
          ),
        ),
      );
    },
  );
}

class _ContactTile extends StatelessWidget {
  const _ContactTile({
    required this.icon,
    required this.title,
    required this.subtitle,
    required this.color,
    required this.onTap,
  });

  final IconData icon;
  final String title;
  final String subtitle;
  final Color color;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final p = context.palette;
    return Material(
      color: p.bgSurfaceAlt,
      borderRadius: BorderRadius.circular(14),
      child: InkWell(
        borderRadius: BorderRadius.circular(14),
        onTap: onTap,
        child: Padding(
          padding: const EdgeInsets.all(14),
          child: Row(
            children: [
              CircleAvatar(
                backgroundColor: color,
                foregroundColor: p.onPrimary,
                child: Icon(icon),
              ),
              const SizedBox(width: 14),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      title,
                      style: AppTextStyles.answer(context)
                          .copyWith(fontWeight: FontWeight.w700),
                    ),
                    Text(subtitle, style: AppTextStyles.body(context)),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

/// Dialog panggilan: "Berdering…" lalu teks muncul huruf demi huruf.
class PhoneDialog extends StatefulWidget {
  const PhoneDialog({super.key, required this.message});

  final String message;

  @override
  State<PhoneDialog> createState() => _PhoneDialogState();
}

class _PhoneDialogState extends State<PhoneDialog> {
  Timer? _timer;
  bool _connected = false;
  int _chars = 0;

  @override
  void initState() {
    super.initState();
    _timer = Timer(AnimDurations.phoneRing, _connect);
  }

  void _connect() {
    if (!mounted) return;
    setState(() => _connected = true);
    _timer = Timer.periodic(AnimDurations.typewriterChar, (t) {
      if (!mounted) return t.cancel();
      if (_chars >= widget.message.length) return t.cancel();
      setState(() => _chars++);
    });
  }

  @override
  void dispose() {
    _timer?.cancel();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final p = context.palette;
    return Dialog(
      child: Padding(
        padding: const EdgeInsets.all(24),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            CircleAvatar(
              radius: 34,
              backgroundColor: p.brandPrimarySoft,
              child: Icon(
                Icons.phone_in_talk,
                size: 34,
                color: p.brandPrimary,
              ),
            )
                .animate(
                  target: _connected ? 0 : 1,
                  onPlay: (c) => c.repeat(reverse: true),
                )
                .scaleXY(begin: 0.94, end: 1.08, duration: 450.ms),
            const SizedBox(height: 16),
            if (!_connected)
              Text(Strings.ringing, style: AppTextStyles.title(context))
            else
              Text(
                widget.message.substring(0, _chars),
                style: AppTextStyles.answer(context).copyWith(height: 1.4),
              ),
            const SizedBox(height: 20),
            KuinButton(
              label: Strings.closeCall,
              icon: Icons.call_end,
              onPressed: () => Navigator.of(context).pop(),
            ),
          ],
        ),
      ),
    );
  }
}
