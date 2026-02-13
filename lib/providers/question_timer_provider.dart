import 'dart:async';
import 'package:flutter/material.dart';

class QuestionTimerProvider with ChangeNotifier {
  static const int maxSeconds = 20 * 60; // 20 dakika
  int _remainingSeconds = maxSeconds;
  Timer? _timer;
  DateTime? _assignedAt;
  bool _isExpired = false;

  int get remainingSeconds => _remainingSeconds;
  bool get isExpired => _isExpired;

  void start(DateTime assignedAt) {
    _assignedAt = assignedAt;
    final now = DateTime.now();
    final elapsed = now.difference(assignedAt).inSeconds;
    _remainingSeconds = maxSeconds - elapsed;
    if (_remainingSeconds <= 0) {
      _remainingSeconds = 0;
      _isExpired = true;
      notifyListeners();
      return;
    }
    _isExpired = false;
    _timer?.cancel();
    _timer = Timer.periodic(const Duration(seconds: 1), (timer) {
      _remainingSeconds--;
      if (_remainingSeconds <= 0) {
        _remainingSeconds = 0;
        _isExpired = true;
        timer.cancel();
      }
      notifyListeners();
    });
    notifyListeners();
  }

  void stop() {
    _timer?.cancel();
    _timer = null;
  }

  void reset() {
    stop();
    _remainingSeconds = maxSeconds;
    _isExpired = false;
    notifyListeners();
  }

  @override
  void dispose() {
    stop();
    super.dispose();
  }

  String get formattedTime {
    final minutes = (_remainingSeconds ~/ 60).toString().padLeft(2, '0');
    final seconds = (_remainingSeconds % 60).toString().padLeft(2, '0');
    return '$minutes:$seconds';
  }
}
