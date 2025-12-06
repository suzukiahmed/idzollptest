import 'dart:async';

import 'package:flutter/material.dart';
import 'package:idzo_lite/app/core/utils/widgets/build_text_widget.dart';

class CountdownTimer extends StatefulWidget {
  final int initialSeconds;
  final double fontSize;
  final FontWeight fontWeight;
  final Color color;
  final String? timerEntTitle;
  final VoidCallback?
      onTimerComplete; // Callback function to run when timer completes

  final Color? timedOutColor;

  const CountdownTimer({
    super.key,
    required this.initialSeconds,
    this.fontSize = 24,
    this.fontWeight = FontWeight.bold,
    this.color = Colors.black,
    this.timedOutColor,
    this.timerEntTitle,
    this.onTimerComplete, // Optional callback parameter
  });

  @override
  _CountdownTimerState createState() => _CountdownTimerState();
}

class _CountdownTimerState extends State<CountdownTimer> {
  late int _remainingSeconds;
  late Timer _timer;
  bool _hasCompleted = false; // Flag to ensure callback is only called once

  @override
  void initState() {
    super.initState();
    _remainingSeconds = widget.initialSeconds;
    _hasCompleted = false;
    _startTimer();
  }

  // Start the countdown timer
  void _startTimer() {
    _timer = Timer.periodic(const Duration(seconds: 1), (timer) {
      if (_remainingSeconds > 0) {
        setState(() {
          _remainingSeconds--;
        });
      } else {
        _timer.cancel();
        // Call the callback function when timer completes
        if (!_hasCompleted && widget.onTimerComplete != null) {
          _hasCompleted = true;
          widget.onTimerComplete!();
        }
      }
    });
  }

  // Format the remaining time as mm:ss
  String _formatTime(int seconds) {
    int minutes = seconds ~/ 60;
    int remainingSeconds = seconds % 60;
    return "${minutes.toString().padLeft(2, '0')}:${remainingSeconds.toString().padLeft(2, '0')}";
  }

  @override
  void dispose() {
    _timer.cancel();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return BuildTextWidget(
      _remainingSeconds <= 0
          ? widget.timerEntTitle ?? "Time's up!"
          : _formatTime(_remainingSeconds), // Display the formatted time
      fontSize: widget.fontSize,
      fontWeight: widget.fontWeight,
      color: _remainingSeconds <= 0
          ? (widget.timedOutColor ?? Colors.red)
          : widget.color,
    );
  }
}
