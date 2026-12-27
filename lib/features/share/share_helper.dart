import 'dart:io';
import 'dart:ui' as ui;

import 'package:flutter/foundation.dart';
import 'package:material_ui/material_ui.dart';
import 'package:flutter/rendering.dart';
import 'package:path_provider/path_provider.dart';
import 'package:share_plus/share_plus.dart';

import '../../data/models/game_session.dart';
import '../../domain/scoring.dart';

class ShareHelper {
  static Future<void> shareResultCard({
    required GlobalKey repaintKey,
    required GameSessionResult session,
    required String playerName,
  }) async {
    final title = titleFor(session.scorePercent).title;
    final shareText =
        'Aku ternyata ${session.scorePercent}% UIN — $title! Kamu seberapa UIN? #SeberapaUINKamu #Kuin';

    if (kIsWeb) {
      await Share.share(shareText);
      return;
    }

    try {
      final boundary = repaintKey.currentContext?.findRenderObject()
          as RenderRepaintBoundary?;
      if (boundary == null) {
        await Share.share(shareText);
        return;
      }

      final ui.Image image = await boundary.toImage(pixelRatio: 3.0);
      final ByteData? byteData =
          await image.toByteData(format: ui.ImageByteFormat.png);

      if (byteData == null) {
        await Share.share(shareText);
        return;
      }

      final tempDir = await getTemporaryDirectory();
      final file = File('${tempDir.path}/kuin_result_${session.id}.png');
      await file.writeAsBytes(byteData.buffer.asUint8List());

      await Share.shareXFiles(
        [XFile(file.path)],
        text: shareText,
      );
    } catch (_) {
      await Share.share(shareText);
    }
  }
}
