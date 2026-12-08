import 'package:flutter/material.dart';

import 'providers/game_provider.dart';
import 'screens/home_screen.dart';
import 'theme/app_theme.dart';

void main() {
  runApp(const KuinApp());
}

class KuinApp extends StatefulWidget {
  const KuinApp({super.key});

  @override
  State<KuinApp> createState() => _KuinAppState();
}

class _KuinAppState extends State<KuinApp> {
  late final GameProvider _gameProvider;

  @override
  void initState() {
    super.initState();
    _gameProvider = GameProvider();
  }

  @override
  void dispose() {
    _gameProvider.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return ListenableBuilder(
      listenable: _gameProvider,
      builder: (context, _) {
        return MaterialApp(
          title: 'Kuin — Kuis Seberapa UIN Kamu',
          debugShowCheckedModeBanner: false,
          theme: AppTheme.lightTheme,
          darkTheme: AppTheme.darkTheme,
          themeMode: _gameProvider.themeMode,
          home: HomeScreen(provider: _gameProvider),
        );
      },
    );
  }
}
