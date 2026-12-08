import 'dart:math' as math;
import 'package:flutter/material.dart';

import '../data/quiz_data.dart';
import '../providers/game_provider.dart';
import '../theme/app_theme.dart';

class KhsScreen extends StatelessWidget {
  final GameProvider provider;

  const KhsScreen({super.key, required this.provider});

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final primaryColor = isDark
        ? KuinColors.darkBrandPrimary
        : KuinColors.lightBrandPrimary;
    final brassColor = isDark
        ? KuinColors.darkAccentBrass
        : KuinColors.lightAccentBrass;
    final brassSoft = isDark
        ? KuinColors.darkAccentBrassSoft
        : KuinColors.lightAccentBrassSoft;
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

    final results = provider.stageResults;
    int totalSks = 0;
    int totalCorrect = 0;
    int totalQuestions = 0;
    double totalWeightedMutu = 0;

    for (var r in results) {
      totalSks += r.sks;
      totalCorrect += r.score;
      totalQuestions += r.total;
      totalWeightedMutu += (r.mutu * r.sks);
    }

    final ipk = totalSks > 0 ? totalWeightedMutu / totalSks : 0.0;
    final predikat = getPredikat(ipk);
    final personality = getPersonality(ipk);

    return Scaffold(
      appBar: AppBar(
        leading: IconButton(
          icon: const Icon(Icons.arrow_back),
          onPressed: () => Navigator.pop(context),
        ),
        title: const Text('Kartu Hasil Studi'),
        centerTitle: true,
      ),
      body: SafeArea(
        child: Center(
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 440),
            child: ListView(
              padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 16),
              children: [
                // Paper Card
                Container(
                  padding: const EdgeInsets.all(18),
                  decoration: BoxDecoration(
                    color: bgSurface,
                    borderRadius: BorderRadius.circular(16),
                    border: Border.all(color: borderSubtle, width: 1.5),
                  ),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      // Header
                      Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                'KARTU HASIL STUDI (KHS)',
                                style: TextStyle(
                                  fontFamily: 'serif',
                                  fontSize: 16,
                                  fontWeight: FontWeight.w800,
                                  color: primaryColor,
                                ),
                              ),
                              const SizedBox(height: 2),
                              Text(
                                'Evaluasi Pengetahuan Ke-UIN-an · Kuin',
                                style: TextStyle(
                                    fontSize: 12, color: textSecondary),
                              ),
                            ],
                          ),
                          Icon(Icons.verified, color: primaryColor, size: 28),
                        ],
                      ),

                      const SizedBox(height: 12),
                      Divider(color: primaryColor, thickness: 2),
                      const SizedBox(height: 12),

                      // Student Meta
                      Container(
                        padding: const EdgeInsets.all(12),
                        decoration: BoxDecoration(
                          color: bgSurfaceAlt,
                          borderRadius: BorderRadius.circular(10),
                        ),
                        child: Row(
                          mainAxisAlignment: MainAxisAlignment.spaceBetween,
                          children: [
                            Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(
                                  'Nama Mahasiswa',
                                  style: TextStyle(
                                      fontSize: 11, color: textSecondary),
                                ),
                                const SizedBox(height: 2),
                                Text(
                                  provider.playerName,
                                  style: const TextStyle(
                                      fontSize: 14,
                                      fontWeight: FontWeight.bold),
                                ),
                              ],
                            ),
                            Column(
                              crossAxisAlignment: CrossAxisAlignment.end,
                              children: [
                                Text(
                                  'Total SKS Ditempuh',
                                  style: TextStyle(
                                      fontSize: 11, color: textSecondary),
                                ),
                                const SizedBox(height: 2),
                                Text(
                                  '$totalSks SKS',
                                  style: const TextStyle(
                                      fontSize: 14,
                                      fontWeight: FontWeight.bold),
                                ),
                              ],
                            ),
                          ],
                        ),
                      ),

                      const SizedBox(height: 16),

                      // KHS Table
                      Table(
                        columnWidths: const {
                          0: FlexColumnWidth(2.8),
                          1: FlexColumnWidth(1),
                          2: FlexColumnWidth(1.2),
                          3: FlexColumnWidth(1),
                          4: FlexColumnWidth(1.1),
                        },
                        children: [
                          // Header Row
                          TableRow(
                            decoration: BoxDecoration(
                              border: Border(
                                  bottom: BorderSide(
                                      color: borderSubtle, width: 1.5)),
                            ),
                            children: [
                              _buildTh('Mata Uji (Stage)'),
                              _buildTh('SKS', alignRight: true),
                              _buildTh('Skor', alignRight: true),
                              _buildTh('Nilai', alignRight: true),
                              _buildTh('Mutu', alignRight: true),
                            ],
                          ),
                          // Content Rows
                          for (int i = 0; i < results.length; i++)
                            TableRow(
                              decoration: BoxDecoration(
                                border: Border(
                                    bottom: BorderSide(color: borderSubtle)),
                              ),
                              children: [
                                _buildTd('${i + 1}. ${results[i].stageName}',
                                    isBold: true),
                                _buildTd('${results[i].sks}', alignRight: true),
                                _buildTd('${results[i].score}/${results[i].total}',
                                    alignRight: true),
                                _buildTd(results[i].letter,
                                    alignRight: true, isBold: true),
                                _buildTd(
                                    results[i]
                                        .mutu
                                        .toStringAsFixed(1)
                                        .replaceAll('.', ','),
                                    alignRight: true),
                              ],
                            ),
                          // Footer Row
                          TableRow(
                            decoration: BoxDecoration(
                              border: Border(
                                  top: BorderSide(
                                      color: primaryColor, width: 2)),
                            ),
                            children: [
                              _buildTd('Total / IPK', isBold: true),
                              _buildTd('$totalSks',
                                  alignRight: true, isBold: true),
                              _buildTd('$totalCorrect/$totalQuestions',
                                  alignRight: true, isBold: true),
                              _buildTd('—', alignRight: true, isBold: true),
                              _buildTd(formatIpk(ipk),
                                  alignRight: true,
                                  isBold: true,
                                  color: primaryColor),
                            ],
                          ),
                        ],
                      ),

                      const SizedBox(height: 20),
                      Divider(color: borderSubtle, thickness: 1),
                      const SizedBox(height: 12),

                      // Footer Stamp
                      Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                'Predikat Kelulusan',
                                style: TextStyle(
                                    fontSize: 11, color: textSecondary),
                              ),
                              const SizedBox(height: 2),
                              Text(
                                personality.title,
                                style: const TextStyle(
                                  fontSize: 14,
                                  fontWeight: FontWeight.bold,
                                ),
                              ),
                            ],
                          ),
                          Transform.rotate(
                            angle: -2.5 * math.pi / 180,
                            child: Container(
                              padding: const EdgeInsets.symmetric(
                                  horizontal: 10, vertical: 4),
                              decoration: BoxDecoration(
                                color: brassSoft,
                                borderRadius: BorderRadius.circular(6),
                                border:
                                    Border.all(color: brassColor, width: 2),
                              ),
                              child: Text(
                                predikat.toUpperCase(),
                                style: TextStyle(
                                  fontFamily: 'serif',
                                  fontSize: 13,
                                  fontWeight: FontWeight.w800,
                                  color: brassColor,
                                  letterSpacing: 0.5,
                                ),
                              ),
                            ),
                          ),
                        ],
                      ),
                    ],
                  ),
                ),

                const SizedBox(height: 20),

                SizedBox(
                  width: double.infinity,
                  height: 50,
                  child: ElevatedButton(
                    style: ElevatedButton.styleFrom(
                      backgroundColor: primaryColor,
                      foregroundColor: isDark ? Colors.black : Colors.white,
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(12),
                      ),
                    ),
                    onPressed: () => Navigator.pop(context),
                    child: const Text(
                      'Kembali ke Ringkasan Hasil',
                      style:
                          TextStyle(fontSize: 15, fontWeight: FontWeight.bold),
                    ),
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildTh(String title, {bool alignRight = false}) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 8, horizontal: 4),
      child: Text(
        title,
        textAlign: alignRight ? TextAlign.right : TextAlign.left,
        style: const TextStyle(
          fontSize: 11,
          fontWeight: FontWeight.bold,
          color: Colors.grey,
        ),
      ),
    );
  }

  Widget _buildTd(String text,
      {bool alignRight = false, bool isBold = false, Color? color}) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 10, horizontal: 4),
      child: Text(
        text,
        textAlign: alignRight ? TextAlign.right : TextAlign.left,
        style: TextStyle(
          fontSize: 13,
          fontWeight: isBold ? FontWeight.bold : FontWeight.normal,
          color: color,
        ),
      ),
    );
  }
}
