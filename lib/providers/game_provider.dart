import 'dart:async';
import 'package:flutter/material.dart';

import '../data/quiz_data.dart';
import '../models/quiz_models.dart';

class GameProvider extends ChangeNotifier {
  // Settings & Profile
  String _playerName = 'Mahasiswa Baru';
  ThemeMode _themeMode = ThemeMode.light;
  bool _sfxEnabled = true;
  bool _musicEnabled = false;
  bool _vibrateEnabled = true;

  double? _bestIpk;
  String? _bestPredikat;

  final List<LeaderboardItem> _leaderboard = List.from(defaultLeaderboard);

  // Active Game State
  int _currentStageIndex = 0;
  int _currentQuestionIndex = 0;
  int _currentStageScore = 0;
  bool _isAnswered = false;
  int? _selectedAnswerIndex;
  bool _isTimeout = false;

  int _timeLeft = 20;
  Timer? _timer;

  final List<StageResult> _stageResults = [];

  // Getters
  String get playerName => _playerName;
  ThemeMode get themeMode => _themeMode;
  bool get sfxEnabled => _sfxEnabled;
  bool get musicEnabled => _musicEnabled;
  bool get vibrateEnabled => _vibrateEnabled;
  double? get bestIpk => _bestIpk;
  String? get bestPredikat => _bestPredikat;

  int get currentStageIndex => _currentStageIndex;
  int get currentQuestionIndex => _currentQuestionIndex;
  int get currentStageScore => _currentStageScore;
  bool get isAnswered => _isAnswered;
  int? get selectedAnswerIndex => _selectedAnswerIndex;
  bool get isTimeout => _isTimeout;
  int get timeLeft => _timeLeft;
  List<StageResult> get stageResults => List.unmodifiable(_stageResults);

  QuizStage get currentStage => quizStagesData[_currentStageIndex];
  Question get currentQuestion =>
      currentStage.questions[_currentQuestionIndex];

  List<LeaderboardItem> get fullLeaderboard {
    final list = _leaderboard.map((e) => e.copyWith(isMe: false)).toList();
    if (_bestIpk != null) {
      list.add(LeaderboardItem(
        name: _playerName.isEmpty ? 'Mahasiswa Baru' : _playerName,
        ipk: _bestIpk!,
        predikat: _bestPredikat ?? getPredikat(_bestIpk!),
        isMe: true,
      ));
    }
    list.sort((a, b) => b.ipk.compareTo(a.ipk));
    return list;
  }

  // Setter Actions
  void setPlayerName(String name) {
    _playerName = name.trim().isEmpty ? 'Mahasiswa Baru' : name.trim();
    notifyListeners();
  }

  void setThemeMode(ThemeMode mode) {
    _themeMode = mode;
    notifyListeners();
  }

  void setSfx(bool val) {
    _sfxEnabled = val;
    notifyListeners();
  }

  void setMusic(bool val) {
    _musicEnabled = val;
    notifyListeners();
  }

  void setVibrate(bool val) {
    _vibrateEnabled = val;
    notifyListeners();
  }

  void resetProgress() {
    _bestIpk = null;
    _bestPredikat = null;
    _playerName = 'Mahasiswa Baru';
    notifyListeners();
  }

  // Quiz Navigation & Logic
  void startNewGame() {
    _currentStageIndex = 0;
    _stageResults.clear();
    _resetStageData();
  }

  void _resetStageData() {
    _currentQuestionIndex = 0;
    _currentStageScore = 0;
    _isAnswered = false;
    _selectedAnswerIndex = null;
    _isTimeout = false;
    _stopTimer();
  }

  void prepareQuestion() {
    _isAnswered = false;
    _selectedAnswerIndex = null;
    _isTimeout = false;
    _timeLeft = currentStage.timePerQuestion;
    _stopTimer();

    _timer = Timer.periodic(const Duration(seconds: 1), (timer) {
      if (_timeLeft > 0) {
        _timeLeft--;
        notifyListeners();
      } else {
        _stopTimer();
        _handleTimeout();
      }
    });
    notifyListeners();
  }

  void _stopTimer() {
    _timer?.cancel();
    _timer = null;
  }

  void submitAnswer(int index) {
    if (_isAnswered) return;
    _stopTimer();
    _isAnswered = true;
    _selectedAnswerIndex = index;

    if (index == currentQuestion.correct) {
      _currentStageScore++;
    }
    notifyListeners();
  }

  void _handleTimeout() {
    if (_isAnswered) return;
    _isAnswered = true;
    _isTimeout = true;
    notifyListeners();
  }

  bool nextQuestion() {
    if (_currentQuestionIndex < currentStage.questions.length - 1) {
      _currentQuestionIndex++;
      prepareQuestion();
      return true;
    } else {
      _finishStage();
      return false;
    }
  }

  void _finishStage() {
    _stopTimer();
    final gradeData = scoreToGrade(_currentStageScore);
    _stageResults.add(StageResult(
      stageName: currentStage.name,
      sks: currentStage.sks,
      score: _currentStageScore,
      total: currentStage.questions.length,
      letter: gradeData['letter'] as String,
      mutu: gradeData['mutu'] as double,
    ));
    notifyListeners();
  }

  bool advanceToNextStage() {
    if (_currentStageIndex < quizStagesData.length - 1) {
      _currentStageIndex++;
      _resetStageData();
      notifyListeners();
      return true;
    } else {
      _calculateFinalResults();
      return false;
    }
  }

  void _calculateFinalResults() {
    int totalSks = 0;
    double weightedMutu = 0;

    for (var res in _stageResults) {
      totalSks += res.sks;
      weightedMutu += (res.mutu * res.sks);
    }

    final finalIpk = totalSks > 0 ? weightedMutu / totalSks : 0.0;
    final predikat = getPredikat(finalIpk);

    if (_bestIpk == null || finalIpk > _bestIpk!) {
      _bestIpk = double.parse(finalIpk.toStringAsFixed(2));
      _bestPredikat = predikat;
    }
    notifyListeners();
  }

  @override
  void dispose() {
    _stopTimer();
    super.dispose();
  }
}
