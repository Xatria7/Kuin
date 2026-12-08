import 'package:flutter/material.dart';

import '../data/quiz_data.dart';
import '../models/quiz_models.dart';
import '../providers/game_provider.dart';
import '../theme/app_theme.dart';

class LeaderboardScreen extends StatelessWidget {
  final GameProvider provider;

  const LeaderboardScreen({super.key, required this.provider});

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final primaryColor = isDark
        ? KuinColors.darkBrandPrimary
        : KuinColors.lightBrandPrimary;
    final primarySoft = isDark
        ? KuinColors.darkBrandPrimarySoft
        : KuinColors.lightBrandPrimarySoft;
    final bgSurface = isDark
        ? KuinColors.darkBgSurface
        : KuinColors.lightBgSurface;
    final bgSurfaceAlt = isDark
        ? KuinColors.darkBgSurfaceAlt
        : KuinColors.lightBgSurfaceAlt;
    final borderSubtle = isDark
        ? KuinColors.darkBorderSubtle
        : KuinColors.lightBorderSubtle;
    final textSecondary = isDark
        ? KuinColors.darkTextSecondary
        : KuinColors.lightTextSecondary;
    final brassColor = isDark
        ? KuinColors.darkAccentBrass
        : KuinColors.lightAccentBrass;

    final fullList = provider.fullLeaderboard;
    final myIndex = fullList.indexWhere((item) => item.isMe);

    LeaderboardItem? myItem;
    if (myIndex != -1) {
      myItem = fullList[myIndex];
    }

    return Scaffold(
      appBar: AppBar(
        leading: IconButton(
          icon: const Icon(Icons.arrow_back),
          onPressed: () => Navigator.pop(context),
        ),
        title: const Text('Leaderboard'),
        centerTitle: true,
      ),
      body: SafeArea(
        child: Center(
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 440),
            child: ListView(
              padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 16),
              children: [
                // Highlight Box for Player
                Container(
                  padding: const EdgeInsets.all(16),
                  decoration: BoxDecoration(
                    color: primarySoft,
                    borderRadius: BorderRadius.circular(16),
                    border: Border.all(color: primaryColor, width: 1.5),
                  ),
                  child: Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            'POSISI KAMU SAAT INI',
                            style: TextStyle(
                              fontSize: 11,
                              fontWeight: FontWeight.bold,
                              color: primaryColor,
                              letterSpacing: 0.5,
                            ),
                          ),
                          const SizedBox(height: 4),
                          Text(
                            provider.playerName,
                            style: const TextStyle(
                              fontSize: 16,
                              fontWeight: FontWeight.bold,
                            ),
                          ),
                          const SizedBox(height: 2),
                          Text(
                            myItem != null
                                ? myItem.predikat
                                : 'Belum ada IPK — main dulu yuk!',
                            style:
                                TextStyle(fontSize: 13, color: textSecondary),
                          ),
                        ],
                      ),
                      Column(
                        crossAxisAlignment: CrossAxisAlignment.end,
                        children: [
                          Text(
                            myIndex != -1 ? 'Peringkat #${myIndex + 1}' : 'Peringkat —',
                            style:
                                TextStyle(fontSize: 12, color: textSecondary),
                          ),
                          const SizedBox(height: 4),
                          Text(
                            provider.bestIpk != null
                                ? formatIpk(provider.bestIpk!)
                                : '—',
                            style: TextStyle(
                              fontFamily: 'serif',
                              fontSize: 22,
                              fontWeight: FontWeight.w800,
                              color: primaryColor,
                            ),
                          ),
                        ],
                      ),
                    ],
                  ),
                ),

                const SizedBox(height: 20),

                // Top 10 List
                ListView.separated(
                  shrinkWrap: true,
                  physics: const NeverScrollableScrollPhysics(),
                  itemCount: fullList.length > 10 ? 10 : fullList.length,
                  separatorBuilder: (context, index) =>
                      const SizedBox(height: 8),
                  itemBuilder: (context, index) {
                    final item = fullList[index];
                    final rank = index + 1;

                    Color rankBg = bgSurfaceAlt;
                    Color rankText = textSecondary;
                    if (rank == 1) {
                      rankBg = brassColor;
                      rankText = Colors.white;
                    } else if (rank == 2) {
                      rankBg = const Color(0xFF7D8B86);
                      rankText = Colors.white;
                    } else if (rank == 3) {
                      rankBg = const Color(0xFFA66E4E);
                      rankText = Colors.white;
                    }

                    return Container(
                      padding: const EdgeInsets.symmetric(
                          horizontal: 14, vertical: 12),
                      decoration: BoxDecoration(
                        color: item.isMe ? primarySoft : bgSurface,
                        borderRadius: BorderRadius.circular(14),
                        border: Border.all(
                          color: item.isMe ? primaryColor : borderSubtle,
                          width: item.isMe ? 1.5 : 1,
                        ),
                      ),
                      child: Row(
                        children: [
                          Container(
                            width: 32,
                            height: 32,
                            alignment: Alignment.center,
                            decoration: BoxDecoration(
                              color: rankBg,
                              borderRadius: BorderRadius.circular(8),
                            ),
                            child: Text(
                              '$rank',
                              style: TextStyle(
                                fontWeight: FontWeight.bold,
                                color: rankText,
                                fontSize: 14,
                              ),
                            ),
                          ),
                          const SizedBox(width: 14),
                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(
                                  '${item.name}${item.isMe ? " (Kamu)" : ""}',
                                  style: const TextStyle(
                                    fontWeight: FontWeight.w600,
                                    fontSize: 15,
                                  ),
                                ),
                                Text(
                                  item.predikat,
                                  style: TextStyle(
                                    fontSize: 12,
                                    color: textSecondary,
                                  ),
                                ),
                              ],
                            ),
                          ),
                          Text(
                            formatIpk(item.ipk),
                            style: TextStyle(
                              fontFamily: 'serif',
                              fontSize: 17,
                              fontWeight: FontWeight.bold,
                              color: primaryColor,
                            ),
                          ),
                        ],
                      ),
                    );
                  },
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
