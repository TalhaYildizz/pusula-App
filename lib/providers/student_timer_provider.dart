import 'dart:async';
import 'package:flutter/material.dart';
import 'package:intl/intl.dart';

class StudentTimerProvider with ChangeNotifier {
  final DateTime _targetDate = DateTime(2025, 6, 21, 10, 15);
  Timer? _timer;
  int _days = 0;
  int _hours = 0;
  int _minutes = 0;
  int _seconds = 0;

  StudentTimerProvider() {
    _startTimer();
  }

  void _startTimer() {
    _updateTime();
    _timer = Timer.periodic(const Duration(seconds: 1), (timer) {
      _updateTime();
    });
  }

  void _updateTime() {
    final now = DateTime.now();
    final difference = _targetDate.difference(now);

    _days = difference.inDays;
    _hours = difference.inHours.remainder(24);
    _minutes = difference.inMinutes.remainder(60);
    _seconds = difference.inSeconds.remainder(60);

    notifyListeners();
  }

  String get formattedTargetDate {
    final formatter = DateFormat('d MMMM yyyy HH:mm', 'tr_TR');
    return formatter.format(_targetDate);
  }

  int get days => _days;
  int get hours => _hours;
  int get minutes => _minutes;
  int get seconds => _seconds;

  @override
  void dispose() {
    _timer?.cancel();
    super.dispose();
  }
}
