import 'dart:async';

import 'package:flutter/foundation.dart';

import '../models/pomodoro_mode.dart';

class PomodoroService extends ChangeNotifier {
  PomodoroMode _mode = PomodoroMode.focus;
  late int _remainingSeconds = _mode.seconds;
  Timer? _ticker;
  bool _isRunning = false;
  int _completedFocusSessions = 0;
  int _totalFocusSeconds = 0;

  PomodoroMode get mode => _mode;
  int get remainingSeconds => _remainingSeconds;
  bool get isRunning => _isRunning;
  int get completedFocusSessions => _completedFocusSessions;
  int get totalFocusSeconds => _totalFocusSeconds;
  int get totalDuration => _mode.seconds;

  double get progress {
    if (totalDuration == 0) return 0;
    return 1 - (_remainingSeconds / totalDuration);
  }

  String get formattedTime {
    final minutes = (_remainingSeconds ~/ 60).toString().padLeft(2, '0');
    final seconds = (_remainingSeconds % 60).toString().padLeft(2, '0');
    return '$minutes:$seconds';
  }

  String get focusTimeLabel {
    final hours = _totalFocusSeconds ~/ 3600;
    final minutes = (_totalFocusSeconds % 3600) ~/ 60;
    if (hours > 0) {
      return '${hours}h ${minutes}m';
    }
    return '${minutes}m';
  }

  void selectMode(PomodoroMode mode) {
    _ticker?.cancel();
    _mode = mode;
    _remainingSeconds = mode.seconds;
    _isRunning = false;
    notifyListeners();
  }

  void toggleTimer() {
    if (_isRunning) {
      pause();
    } else {
      start();
    }
  }

  void start() {
    if (_isRunning) return;
    _isRunning = true;
    _ticker?.cancel();
    _ticker = Timer.periodic(const Duration(seconds: 1), _tick);
    notifyListeners();
  }

  void pause() {
    _ticker?.cancel();
    _isRunning = false;
    notifyListeners();
  }

  void reset() {
    _ticker?.cancel();
    _isRunning = false;
    _remainingSeconds = _mode.seconds;
    notifyListeners();
  }

  void skip() {
    _ticker?.cancel();
    _isRunning = false;
    _handleCompletion(advance: true);
  }

  void _tick(Timer timer) {
    if (_remainingSeconds > 0) {
      _remainingSeconds--;
      if (_mode == PomodoroMode.focus) {
        _totalFocusSeconds++;
      }
      notifyListeners();
      return;
    }
    _handleCompletion(advance: true);
  }

  void _handleCompletion({required bool advance}) {
    if (_mode == PomodoroMode.focus && _remainingSeconds == 0) {
      _completedFocusSessions++;
    }

    if (advance) {
      if (_mode == PomodoroMode.focus) {
        _mode = (_completedFocusSessions % 4 == 0)
            ? PomodoroMode.longBreak
            : PomodoroMode.shortBreak;
      } else {
        _mode = PomodoroMode.focus;
      }
    }

    _remainingSeconds = _mode.seconds;
    _isRunning = false;
    _ticker?.cancel();
    notifyListeners();
  }

  @override
  void dispose() {
    _ticker?.cancel();
    super.dispose();
  }
}

