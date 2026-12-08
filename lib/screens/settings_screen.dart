import 'package:flutter/material.dart';

import '../providers/game_provider.dart';
import '../theme/app_theme.dart';

class SettingsScreen extends StatefulWidget {
  final GameProvider provider;

  const SettingsScreen({super.key, required this.provider});

  @override
  State<SettingsScreen> createState() => _SettingsScreenState();
}

class _SettingsScreenState extends State<SettingsScreen> {
  late TextEditingController _nameController;
  bool _showResetNotice = false;

  @override
  void initState() {
    super.initState();
    _nameController =
        TextEditingController(text: widget.provider.playerName);
  }

  @override
  void dispose() {
    _nameController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final primaryColor = isDark
        ? KuinColors.darkBrandPrimary
        : KuinColors.lightBrandPrimary;
    final bgSurface = isDark
        ? KuinColors.darkBgSurface
        : KuinColors.lightBgSurface;
    final bgSurfaceAlt = isDark
        ? KuinColors.darkBgSurfaceAlt
        : KuinColors.lightBgSurfaceAlt;
    final borderSubtle = isDark
        ? KuinColors.darkBorderSubtle
        : KuinColors.lightBorderSubtle;
    final stateWrong = isDark
        ? KuinColors.darkStateWrong
        : KuinColors.lightStateWrong;
    final textSecondary = isDark
        ? KuinColors.darkTextSecondary
        : KuinColors.lightTextSecondary;

    return Scaffold(
      appBar: AppBar(
        leading: IconButton(
          icon: const Icon(Icons.arrow_back),
          onPressed: () => Navigator.pop(context),
        ),
        title: const Text('Setting'),
        centerTitle: true,
      ),
      body: SafeArea(
        child: Center(
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 440),
            child: ListView(
              padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 16),
              children: [
                // Group 1: Name & Theme
                Container(
                  padding: const EdgeInsets.all(18),
                  decoration: BoxDecoration(
                    color: bgSurface,
                    borderRadius: BorderRadius.circular(16),
                    border: Border.all(color: borderSubtle),
                  ),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      const Text(
                        'Nama Pemain',
                        style: TextStyle(
                          fontSize: 15,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                      const SizedBox(height: 8),
                      TextField(
                        controller: _nameController,
                        maxLength: 24,
                        decoration: InputDecoration(
                          hintText: 'Masukkan nama panggilanmu',
                          contentPadding: const EdgeInsets.symmetric(
                              horizontal: 14, vertical: 12),
                          border: OutlineInputBorder(
                            borderRadius: BorderRadius.circular(12),
                            borderSide: BorderSide(color: borderSubtle),
                          ),
                          focusedBorder: OutlineInputBorder(
                            borderRadius: BorderRadius.circular(12),
                            borderSide: BorderSide(color: primaryColor, width: 2),
                          ),
                        ),
                        onChanged: (val) {
                          widget.provider.setPlayerName(val);
                        },
                      ),
                      const SizedBox(height: 16),
                      const Text(
                        'Tema Tampilan',
                        style: TextStyle(
                          fontSize: 15,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                      const SizedBox(height: 10),
                      Container(
                        padding: const EdgeInsets.all(4),
                        decoration: BoxDecoration(
                          color: bgSurfaceAlt,
                          borderRadius: BorderRadius.circular(12),
                        ),
                        child: Row(
                          children: [
                            Expanded(
                              child: GestureDetector(
                                onTap: () {
                                  widget.provider
                                      .setThemeMode(ThemeMode.light);
                                },
                                child: Container(
                                  padding:
                                      const EdgeInsets.symmetric(vertical: 10),
                                  decoration: BoxDecoration(
                                    color: widget.provider.themeMode ==
                                            ThemeMode.light
                                        ? bgSurface
                                        : Colors.transparent,
                                    borderRadius: BorderRadius.circular(10),
                                  ),
                                  child: Row(
                                    mainAxisAlignment:
                                        MainAxisAlignment.center,
                                    children: [
                                      Icon(Icons.light_mode,
                                          size: 18,
                                          color: widget.provider.themeMode ==
                                                  ThemeMode.light
                                              ? primaryColor
                                              : textSecondary),
                                      const SizedBox(width: 6),
                                      Text(
                                        'Terang',
                                        style: TextStyle(
                                          fontWeight: FontWeight.w600,
                                          color: widget.provider.themeMode ==
                                                  ThemeMode.light
                                              ? primaryColor
                                              : textSecondary,
                                        ),
                                      ),
                                    ],
                                  ),
                                ),
                              ),
                            ),
                            Expanded(
                              child: GestureDetector(
                                onTap: () {
                                  widget.provider.setThemeMode(ThemeMode.dark);
                                },
                                child: Container(
                                  padding:
                                      const EdgeInsets.symmetric(vertical: 10),
                                  decoration: BoxDecoration(
                                    color: widget.provider.themeMode ==
                                            ThemeMode.dark
                                        ? bgSurface
                                        : Colors.transparent,
                                    borderRadius: BorderRadius.circular(10),
                                  ),
                                  child: Row(
                                    mainAxisAlignment:
                                        MainAxisAlignment.center,
                                    children: [
                                      Icon(Icons.dark_mode,
                                          size: 18,
                                          color: widget.provider.themeMode ==
                                                  ThemeMode.dark
                                              ? primaryColor
                                              : textSecondary),
                                      const SizedBox(width: 6),
                                      Text(
                                        'Gelap',
                                        style: TextStyle(
                                          fontWeight: FontWeight.w600,
                                          color: widget.provider.themeMode ==
                                                  ThemeMode.dark
                                              ? primaryColor
                                              : textSecondary,
                                        ),
                                      ),
                                    ],
                                  ),
                                ),
                              ),
                            ),
                          ],
                        ),
                      ),
                    ],
                  ),
                ),

                const SizedBox(height: 16),

                // Group 2: Audio & Haptics
                Container(
                  padding: const EdgeInsets.all(18),
                  decoration: BoxDecoration(
                    color: bgSurface,
                    borderRadius: BorderRadius.circular(16),
                    border: Border.all(color: borderSubtle),
                  ),
                  child: Column(
                    children: [
                      SwitchListTile(
                        contentPadding: EdgeInsets.zero,
                        activeThumbColor: primaryColor,
                        title: const Text('Efek Suara',
                            style: TextStyle(
                                fontWeight: FontWeight.bold, fontSize: 15)),
                        subtitle: Text(
                          'Bunyi klik & umpan balik benar/salah',
                          style: TextStyle(color: textSecondary, fontSize: 13),
                        ),
                        value: widget.provider.sfxEnabled,
                        onChanged: (val) => widget.provider.setSfx(val),
                      ),
                      Divider(color: borderSubtle, height: 1),
                      SwitchListTile(
                        contentPadding: EdgeInsets.zero,
                        activeThumbColor: primaryColor,
                        title: const Text('Musik Latar',
                            style: TextStyle(
                                fontWeight: FontWeight.bold, fontSize: 15)),
                        subtitle: Text(
                          'Nada santai saat mengerjakan soal',
                          style: TextStyle(color: textSecondary, fontSize: 13),
                        ),
                        value: widget.provider.musicEnabled,
                        onChanged: (val) => widget.provider.setMusic(val),
                      ),
                      Divider(color: borderSubtle, height: 1),
                      SwitchListTile(
                        contentPadding: EdgeInsets.zero,
                        activeThumbColor: primaryColor,
                        title: const Text('Getar (Haptic)',
                            style: TextStyle(
                                fontWeight: FontWeight.bold, fontSize: 15)),
                        subtitle: Text(
                          'Getaran singkat di perangkat seluler',
                          style: TextStyle(color: textSecondary, fontSize: 13),
                        ),
                        value: widget.provider.vibrateEnabled,
                        onChanged: (val) => widget.provider.setVibrate(val),
                      ),
                    ],
                  ),
                ),

                const SizedBox(height: 16),

                // Group 3: Reset
                Container(
                  padding: const EdgeInsets.all(18),
                  decoration: BoxDecoration(
                    color: bgSurface,
                    borderRadius: BorderRadius.circular(16),
                    border: Border.all(color: borderSubtle),
                  ),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      const Text(
                        'Reset Progres',
                        style: TextStyle(
                          fontSize: 15,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                      const SizedBox(height: 4),
                      Text(
                        'Hapus IPK terbaik dan riwayat KHS tersimpan.',
                        style: TextStyle(color: textSecondary, fontSize: 13),
                      ),
                      const SizedBox(height: 14),
                      SizedBox(
                        width: double.infinity,
                        height: 48,
                        child: OutlinedButton.icon(
                          style: OutlinedButton.styleFrom(
                            foregroundColor: stateWrong,
                            side: BorderSide(color: stateWrong),
                            shape: RoundedRectangleBorder(
                              borderRadius: BorderRadius.circular(12),
                            ),
                          ),
                          onPressed: () {
                            widget.provider.resetProgress();
                            _nameController.text = widget.provider.playerName;
                            setState(() {
                              _showResetNotice = true;
                            });
                          },
                          icon: const Icon(Icons.delete_sweep_outlined),
                          label: const Text(
                            'Reset Progres Saya',
                            style: TextStyle(fontWeight: FontWeight.bold),
                          ),
                        ),
                      ),
                      if (_showResetNotice) ...[
                        const SizedBox(height: 12),
                        Container(
                          width: double.infinity,
                          padding: const EdgeInsets.symmetric(
                              vertical: 10, horizontal: 14),
                          decoration: BoxDecoration(
                            color: isDark
                                ? KuinColors.darkBrandPrimarySoft
                                : KuinColors.lightBrandPrimarySoft,
                            borderRadius: BorderRadius.circular(10),
                          ),
                          child: Text(
                            'Progres berhasil direset.',
                            textAlign: TextAlign.center,
                            style: TextStyle(
                              color: primaryColor,
                              fontWeight: FontWeight.bold,
                              fontSize: 13,
                            ),
                          ),
                        ),
                      ],
                    ],
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
