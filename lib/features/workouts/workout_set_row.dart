
import 'package:flutter/material.dart';

import '../../database/app_database.dart';

class WorkoutSetRow extends StatefulWidget {
  final WorkoutSet workoutSet;

  final Future<void> Function(
      int reps,
      double? weight,
      bool isCompleted,
      ) onSave;

  final VoidCallback? onCompleted;

  const WorkoutSetRow({
    super.key,
    required this.workoutSet,
    required this.onSave,
    this.onCompleted,
  });


  @override
  State<WorkoutSetRow> createState() => _WorkoutSetRowState();
}

class _WorkoutSetRowState extends State<WorkoutSetRow> {
  late final TextEditingController repsController;
  late final TextEditingController weightController;

  late bool isCompleted;

  @override
  void initState() {
    super.initState();
    repsController = TextEditingController(
      text: widget.workoutSet.reps == 0
          ? ''
          : widget.workoutSet.reps.toString(),
    );

    weightController = TextEditingController(
      text: widget.workoutSet.weight?.toString() ?? '',
    );

    isCompleted = widget.workoutSet.isCompleted;
  }
  Future<void> _pendingSave = Future.value();
  void saveDraft() {
    final repsText = repsController.text.trim();
    final reps = repsText.isEmpty ? 0 : int.tryParse(repsText);

    final weightText = weightController.text.trim();
    final weight = weightText.isEmpty
        ? null
        : double.tryParse(weightText);

    if (reps == null || reps < 0) return;

    if (weightText.isNotEmpty &&
        (weight == null || weight < 0)) {
      return;
    }

    // Queue writes so they happen in the correct order.
    _pendingSave = _pendingSave.then((_) {
      return widget.onSave(reps, weight, isCompleted);
    });
  }
  @override
  void didUpdateWidget(covariant WorkoutSetRow oldWidget) {
    super.didUpdateWidget(oldWidget);

    if (oldWidget.workoutSet.reps != widget.workoutSet.reps &&
        FocusManager.instance.primaryFocus?.hasFocus != true) {
      repsController.text = widget.workoutSet.reps == 0
          ? ''
          : widget.workoutSet.reps.toString();
    }

    if (oldWidget.workoutSet.weight != widget.workoutSet.weight &&
        FocusManager.instance.primaryFocus?.hasFocus != true) {
      weightController.text =
          widget.workoutSet.weight?.toString() ?? '';
    }

    if (oldWidget.workoutSet.isCompleted !=
        widget.workoutSet.isCompleted) {
      isCompleted = widget.workoutSet.isCompleted;
    }
  }

  @override
  void dispose() {
    repsController.dispose();
    weightController.dispose();
    super.dispose();
  }

  Future<void> save({bool? completed}) async {
    await _pendingSave;
    final repsText = repsController.text.trim();
    final reps = repsText.isEmpty ? 0 : int.tryParse(repsText);

    final weightText = weightController.text.trim();
    final weight = weightText.isEmpty
        ? null
        : double.tryParse(weightText);

    if (reps == null ||
        reps < 0 ||
        (weightText.isNotEmpty &&
            (weight == null || weight < 0))) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text('Please enter valid reps and weight.'),
          ),
        );
      }
      return;
    }

    final newCompleted = completed ?? isCompleted;

    if (newCompleted && reps <= 0) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Enter reps before completing a set.'),
        ),
      );
      return;
    }

    final wasCompleted = isCompleted;

    setState(() {
      isCompleted = newCompleted;
    });

    await widget.onSave(reps, weight, newCompleted);

    if (!wasCompleted && newCompleted) {
      widget.onCompleted?.call();
    }
  }

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 5),
      child: Row(
        children: [
          SizedBox(
            width: 30,
            child: Text(
              '${widget.workoutSet.setNumber}',
              style: const TextStyle(
                fontWeight: FontWeight.bold,
              ),
            ),
          ),
          Expanded(
            child: TextField(
              controller: repsController,
              keyboardType: TextInputType.number,
              textAlign: TextAlign.center,
              onChanged: (_) => saveDraft(),
              onSubmitted: (_) => save(),
              onTapOutside: (_) => save(),
              decoration: const InputDecoration(
                hintText: 'Reps',
                isDense: true,
                border: OutlineInputBorder(),
                contentPadding: EdgeInsets.symmetric(
                  horizontal: 8,
                  vertical: 12,
                ),
              ),
            ),
          ),
          const SizedBox(width: 8),
          Expanded(
            child: TextField(
              controller: weightController,
              keyboardType: const TextInputType.numberWithOptions(
                decimal: true,
              ),
              textAlign: TextAlign.center,
              onChanged: (_) => saveDraft(),
              onSubmitted: (_) => save(),
              onTapOutside: (_) => save(),
              decoration: const InputDecoration(
                hintText: 'kg',
                isDense: true,
                border: OutlineInputBorder(),
                contentPadding: EdgeInsets.symmetric(
                  horizontal: 8,
                  vertical: 12,
                ),
              ),
            ),
          ),
          const SizedBox(width: 8),
          Checkbox(
            value: isCompleted,
            onChanged: (value) {
              if (value != null) {
                save(completed: value);
              }
            },
          ),
        ],
      ),
    );
  }
}
