import 'package:material_ui/material_ui.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

/// Mode tema aplikasi. Default terang (nanti disimpan di shared_preferences).
final themeModeProvider = StateProvider<ThemeMode>((ref) => ThemeMode.light);
