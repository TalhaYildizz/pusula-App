import 'package:flutter/material.dart';
import 'package:intl/intl.dart';

class TimerProvider with ChangeNotifier {
  final DateTime _targetDate = DateTime(2025, 6, 21, 10, 15);

  String get formattedTargetDate {
    final formatter = DateFormat('d MMMM yyyy HH:mm', 'tr_TR');
    return formatter.format(_targetDate);
  }

  int get days => _calculateDays();
  int get hours => _calculateHours();
  int get minutes => _calculateMinutes();
  int get seconds => _calculateSeconds();

  int _calculateDays() {
    final difference = _targetDate.difference(DateTime.now());
    return difference.inDays;
  }

  int _calculateHours() {
    final difference = _targetDate.difference(DateTime.now());
    return difference.inHours.remainder(24);
  }

  int _calculateMinutes() {
    final difference = _targetDate.difference(DateTime.now());
    return difference.inMinutes.remainder(60);
  }

  int _calculateSeconds() {
    final difference = _targetDate.difference(DateTime.now());
    return difference.inSeconds.remainder(60);
  }
}
