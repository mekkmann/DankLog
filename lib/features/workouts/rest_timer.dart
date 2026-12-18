
import 'dart:async';
import 'package:flutter/material.dart';

class RestTimer extends StatefulWidget {
  const RestTimer({super.key});

  @override
  State<RestTimer> createState() => RestTimerState();
}

class RestTimerState extends State<RestTimer> {
  Timer? timer;
  int secondsRemaining = 0;

  void start() {
    timer?.cancel();

    setState(() {
      secondsRemaining = 120;
    });

    timer = Timer.periodic(const Duration(seconds: 1), (timer) {
      if (!mounted) {
        timer.cancel();
        return;
      }

      if (secondsRemaining <= 1) {
        timer.cancel();
        setState(() {
          secondsRemaining = 0;
        });
      } else {
        setState(() {
          secondsRemaining--;
        });
      }
    });
  }

  void cancel() {
    timer?.cancel();
    timer = null;

    setState(() {
      secondsRemaining = 0;
    });
  }

  @override
  void dispose() {
    timer?.cancel();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final minutes = (secondsRemaining ~/ 60).toString().padLeft(2, '0');
    final seconds = (secondsRemaining % 60).toString().padLeft(2, '0');

    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        Text(
          secondsRemaining == 0 ? 'Rest' : '$minutes:$seconds',
          style: const TextStyle(
            fontSize: 16,
            fontWeight: FontWeight.bold,
          ),
        ),
        IconButton(
          onPressed: secondsRemaining == 0 ? start : cancel,
          icon: Icon(
            secondsRemaining == 0 ? Icons.play_arrow : Icons.close,
          ),
          tooltip: secondsRemaining == 0 ? 'Start rest timer' : 'Cancel timer',
        ),
      ],
    );
  }
}
