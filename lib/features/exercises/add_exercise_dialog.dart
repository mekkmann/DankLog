
import 'package:flutter/material.dart';

import 'exercise_repository.dart';

class AddExerciseDialog extends StatefulWidget {
  final ExerciseRepository repository;

  const AddExerciseDialog({
    super.key,
    required this.repository,
  });

  @override
  State<AddExerciseDialog> createState() =>
      _AddExerciseDialogState();
}

class _AddExerciseDialogState extends State<AddExerciseDialog> {
  final nameController = TextEditingController();
  final descriptionController = TextEditingController();

  String muscleGroup = 'Chest';
  String equipment = 'Dumbbell';

  bool saving = false;

  final groups = [
    'Chest',
    'Back',
    'Shoulders',
    'Biceps',
    'Triceps',
    'Legs',
    'Glutes',
    'Core',
    'Cardio',
  ];

  final equipmentOptions = [
    'Barbell',
    'Dumbbell',
    'Machine',
    'Cable',
    'Bodyweight',
    'Other',
  ];

  @override
  void dispose() {
    nameController.dispose();
    descriptionController.dispose();
    super.dispose();
  }

  Future<void> saveExercise() async {
    final name = nameController.text.trim();

    if (name.isEmpty || saving) return;

    setState(() => saving = true);

    FocusManager.instance.primaryFocus?.unfocus();

    try {
      await widget.repository.addExercise(
        name: name,
        muscleGroup: muscleGroup,
        equipment: equipment,
        description: descriptionController.text,
      );

      if (!mounted) return;

      Navigator.of(context).pop(true);
    } catch (error) {
      if (!mounted) return;

      setState(() => saving = false);

      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text('Could not save exercise: $error'),
        ),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    return AlertDialog(
      title: const Text('Add Exercise'),
      content: SingleChildScrollView(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            TextField(
              controller: nameController,
              decoration: const InputDecoration(
                labelText: 'Exercise name',
              ),
            ),
            const SizedBox(height: 12),

            DropdownButtonFormField<String>(
              initialValue: muscleGroup,
              decoration: const InputDecoration(
                labelText: 'Muscle group',
              ),
              items: groups.map((group) {
                return DropdownMenuItem(
                  value: group,
                  child: Text(group),
                );
              }).toList(),
              onChanged: (value) {
                if (value != null) {
                  setState(() => muscleGroup = value);
                }
              },
            ),
            const SizedBox(height: 12),

            DropdownButtonFormField<String>(
              initialValue: equipment,
              decoration: const InputDecoration(
                labelText: 'Equipment',
              ),
              items: equipmentOptions.map((item) {
                return DropdownMenuItem(
                  value: item,
                  child: Text(item),
                );
              }).toList(),
              onChanged: (value) {
                if (value != null) {
                  setState(() => equipment = value);
                }
              },
            ),
            const SizedBox(height: 12),

            TextField(
              controller: descriptionController,
              maxLines: 2,
              decoration: const InputDecoration(
                labelText: 'Description (optional)',
              ),
            ),
          ],
        ),
      ),
      actions: [
        TextButton(
          onPressed: saving
              ? null
              : () {
            FocusManager.instance.primaryFocus?.unfocus();
            Navigator.of(context).pop(false);
          },
          child: const Text('Cancel'),
        ),
        FilledButton(
          onPressed: saving ? null : saveExercise,
          child: Text(saving ? 'Saving...' : 'Add'),
        ),
      ],
    );
  }
}
