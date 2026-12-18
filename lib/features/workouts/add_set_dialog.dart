
import 'package:flutter/material.dart';

class AddSetDialog extends StatefulWidget {
  final String exerciseName;

  const AddSetDialog({
    super.key,
    required this.exerciseName,
  });

  @override
  State<AddSetDialog> createState() => _AddSetDialogState();
}

class _AddSetDialogState extends State<AddSetDialog> {
  late final TextEditingController repsController;
  late final TextEditingController weightController;

  @override
  void initState() {
    super.initState();
    repsController = TextEditingController(text: '10');
    weightController = TextEditingController();
  }

  @override
  void dispose() {
    repsController.dispose();
    weightController.dispose();
    super.dispose();
  }

  void save() {
    final reps = int.tryParse(repsController.text);
    final weightText = weightController.text.trim();

    final weight = weightText.isEmpty
        ? null
        : double.tryParse(weightText);

    if (reps == null ||
        reps <= 0 ||
        (weightText.isNotEmpty &&
            (weight == null || weight < 0))) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Enter valid reps and weight.'),
        ),
      );
      return;
    }

    Navigator.of(context).pop({
      'reps': reps,
      'weight': weight,
    });
  }

  @override
  Widget build(BuildContext context) {
    return AlertDialog(
      title: Text('Add set · ${widget.exerciseName}'),
      content: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          TextField(
            controller: repsController,
            keyboardType: TextInputType.number,
            decoration: const InputDecoration(
              labelText: 'Reps',
            ),
          ),
          const SizedBox(height: 12),
          TextField(
            controller: weightController,
            keyboardType: const TextInputType.numberWithOptions(
              decimal: true,
            ),
            decoration: const InputDecoration(
              labelText: 'Weight (kg)',
              hintText: 'Leave blank for bodyweight',
            ),
          ),
        ],
      ),
      actions: [
        TextButton(
          onPressed: () => Navigator.pop(context),
          child: const Text('Cancel'),
        ),
        FilledButton(
          onPressed: save,
          child: const Text('Save set'),
        ),
      ],
    );
  }
}
