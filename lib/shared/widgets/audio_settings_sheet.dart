import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../core/audio/audio_settings.dart';
import '../../core/constants/strings.dart';
import '../../core/theme/app_colors.dart';
import '../../core/theme/app_text_styles.dart';
import 'kuin_button.dart';

Future<void> showAudioSettingsSheet(BuildContext context) {
  return showModalBottomSheet<void>(
    context: context,
    builder: (_) => const _AudioSettingsSheet(),
  );
}

class _AudioSettingsSheet extends ConsumerWidget {
  const _AudioSettingsSheet();

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final s = ref.watch(audioSettingsProvider);
    final ctrl = ref.read(audioSettingsProvider.notifier);
    final p = context.palette;

    return SafeArea(
      child: Padding(
        padding: const EdgeInsets.fromLTRB(20, 20, 20, 24),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(Strings.audioTitle, style: AppTextStyles.title(context)),
            const SizedBox(height: 12),
            SwitchListTile(
              contentPadding: EdgeInsets.zero,
              activeThumbColor: p.brandPrimary,
              title: const Text(
                Strings.musicLabel,
                style: TextStyle(fontWeight: FontWeight.w700),
              ),
              value: s.musicEnabled,
              onChanged: ctrl.setMusicEnabled,
            ),
            Slider(
              value: s.musicVolume,
              activeColor: p.brandPrimary,
              onChanged: s.musicEnabled ? ctrl.setMusicVolume : null,
            ),
            const Divider(),
            SwitchListTile(
              contentPadding: EdgeInsets.zero,
              activeThumbColor: p.brandPrimary,
              title: const Text(
                Strings.sfxLabel,
                style: TextStyle(fontWeight: FontWeight.w700),
              ),
              value: s.sfxEnabled,
              onChanged: ctrl.setSfxEnabled,
            ),
            Slider(
              value: s.sfxVolume,
              activeColor: p.brandPrimary,
              onChanged: s.sfxEnabled ? ctrl.setSfxVolume : null,
            ),
            const SizedBox(height: 12),
            KuinButton(
              label: Strings.closeLabel,
              onPressed: () => Navigator.of(context).pop(),
            ),
          ],
        ),
      ),
    );
  }
}
