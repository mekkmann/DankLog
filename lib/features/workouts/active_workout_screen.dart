
import 'package:flutter/material.dart';

import '../../database/app_database.dart';
import '../exercises/exercise_repository.dart';
import '../workouts/workout_repository.dart';
import 'workout_repository.dart';
import 'workout_set_row.dart';
import 'rest_timer.dart';
import 'dart:async';
class ActiveWorkoutScreen extends StatefulWidget {
  final int workoutId;
  final WorkoutRepository repository;
  final ExerciseRepository exerciseRepository;

  const ActiveWorkoutScreen({
    super.key,
    required this.workoutId,
    required this.repository,
    required this.exerciseRepository,
  });

  @override
  State<ActiveWorkoutScreen> createState() =>
      _ActiveWorkoutScreenState();
}

class _ActiveWorkoutScreenState
    extends State<ActiveWorkoutScreen> {
  late Future<Workout?> workoutFuture;
  bool busy = false;
  final GlobalKey<RestTimerState> restTimerKey =
  GlobalKey<RestTimerState>();
  @override
  void initState() {
    super.initState();
    workoutFuture = widget.repository.getWorkout(widget.workoutId);
  }


  Future<void> saveAsTemplate() async {
    final currentWorkout = await widget.repository.getWorkout(
      widget.workoutId,
    );

    if (currentWorkout == null || !mounted) return;

    final nameController = TextEditingController(
      text: currentWorkout.name,
    );

    final focusNode = FocusNode();

    String? templateName;

    try {
      templateName = await showDialog<String>(
        context: context,
        builder: (dialogContext) {
          return AlertDialog(
            title: const Text('Save as Template'),
            content: TextField(
              controller: nameController,
              focusNode: focusNode,
              autofocus: true,
              decoration: const InputDecoration(
                labelText: 'Template name',
              ),
              textCapitalization: TextCapitalization.sentences,
            ),
            actions: [
              TextButton(
                onPressed: () {
                  Navigator.pop(dialogContext);
                },
                child: const Text('Cancel'),
              ),
              FilledButton(
                onPressed: () {
                  Navigator.pop(
                    dialogContext,
                    nameController.text.trim(),
                  );
                },
                child: const Text('Save'),
              ),
            ],
          );
        },
      );
    } finally {
      focusNode.dispose();
      nameController.dispose();
    }

    if (templateName == null ||
        templateName.isEmpty ||
        !mounted) {
      return;
    }

    await widget.repository.saveTemplate(
      workoutId: widget.workoutId,
      name: templateName,
    );

    if (!mounted) return;

    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(
        content: Text('Workout template saved'),
      ),
    );
  }

  Future<void> addExercise() async {
    final exercises = await widget.exerciseRepository.watchExercises().first;

    if (!mounted) return;

    String searchQuery = '';
    String? selectedMuscleGroup;

    final muscleGroups = exercises
        .map((exercise) => exercise.muscleGroup)
        .toSet()
        .toList()
      ..sort();

    final selectedExercise = await showModalBottomSheet<Exercise>(
      context: context,
      isScrollControlled: true,
      showDragHandle: true,
      builder: (sheetContext) {
        return StatefulBuilder(
          builder: (context, setModalState) {
            final filteredExercises = exercises.where((exercise) {
              final matchesSearch = exercise.name
                  .toLowerCase()
                  .contains(searchQuery.toLowerCase());

              final matchesMuscleGroup = selectedMuscleGroup == null ||
                  exercise.muscleGroup == selectedMuscleGroup;

              return matchesSearch && matchesMuscleGroup;
            }).toList();

            return SafeArea(
              child: SizedBox(
                height: MediaQuery.of(context).size.height * 0.75,
                child: Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 16),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      const Text(
                        'Choose Exercise',
                        style: TextStyle(
                          fontSize: 22,
                          fontWeight: FontWeight.bold,
                        ),
                      ),

                      const SizedBox(height: 16),

                      TextField(
                        onChanged: (value) {
                          setModalState(() {
                            searchQuery = value;
                          });
                        },
                        decoration: const InputDecoration(
                          hintText: 'Search exercises...',
                          prefixIcon: Icon(Icons.search),
                          border: OutlineInputBorder(),
                        ),
                      ),

                      const SizedBox(height: 12),

                      SizedBox(
                        height: 42,
                        child: ListView(
                          scrollDirection: Axis.horizontal,
                          children: [
                            Padding(
                              padding: const EdgeInsets.only(right: 8),
                              child: ChoiceChip(
                                label: const Text('All'),
                                selected: selectedMuscleGroup == null,
                                onSelected: (_) {
                                  setModalState(() {
                                    selectedMuscleGroup = null;
                                  });
                                },
                              ),
                            ),
                            ...muscleGroups.map((group) {
                              return Padding(
                                padding: const EdgeInsets.only(right: 8),
                                child: ChoiceChip(
                                  label: Text(group),
                                  selected: selectedMuscleGroup == group,
                                  onSelected: (_) {
                                    setModalState(() {
                                      selectedMuscleGroup =
                                      selectedMuscleGroup == group
                                          ? null
                                          : group;
                                    });
                                  },
                                ),
                              );
                            }),
                          ],
                        ),
                      ),

                      const SizedBox(height: 12),

                      Expanded(
                        child: filteredExercises.isEmpty
                            ? const Center(
                          child: Text('No exercises found.'),
                        )
                            : ListView.builder(
                          itemCount: filteredExercises.length,
                          itemBuilder: (context, index) {
                            final exercise = filteredExercises[index];

                            return ListTile(
                              title: Text(exercise.name),
                              subtitle: Text(
                                '${exercise.muscleGroup} • ${exercise.equipment}',
                              ),
                              trailing: const Icon(
                                Icons.add_circle_outline,
                              ),
                              onTap: () {
                                Navigator.pop(sheetContext, exercise);
                              },
                            );
                          },
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            );
          },
        );
      },
    );

    if (selectedExercise == null || !mounted) return;

    final existingExercises =
    await widget.repository.watchWorkoutExercises(widget.workoutId).first;

    await widget.repository.addExercise(
      workoutId: widget.workoutId,
      exercise: selectedExercise,
      sortOrder: existingExercises.length,
    );
  }





  Future<void> addSet(WorkoutExercise exercise) async {
    final existing = await widget.repository
        .watchSets(exercise.id)
        .first;

    final previousSet = existing.isEmpty ? null : existing.last;

    await widget.repository.addSet(
      workoutExerciseId: exercise.id,
      setNumber: existing.length + 1,
      reps: previousSet?.reps ?? 0,
      weight: previousSet?.weight,
      isCompleted: false,
    );
  }

  Future<void> deleteSet(WorkoutExercise exercise) async {
    final existing = await widget.repository
        .watchSets(exercise.id)
        .first;

    if(existing.isNotEmpty) {
      await widget.repository.deleteSet(existing.last.id);
    }
  }


  Future<void> finishWorkout() async {
    setState(() => busy = true);

    try {
      await widget.repository.finishWorkout(widget.workoutId);

      if (!mounted) return;
      Navigator.pop(context);
    } catch (error) {
      if (!mounted) return;

      setState(() => busy = false);

      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Could not finish workout: $error')),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    return FutureBuilder<Workout?>(
      future: workoutFuture,
      builder: (context, workoutSnapshot) {
        if (workoutSnapshot.connectionState ==
            ConnectionState.waiting) {
          return const Scaffold(
            body: Center(child: CircularProgressIndicator()),
          );
        }

        final workout = workoutSnapshot.data;

        if (workout == null) {
          return Scaffold(
            appBar: AppBar(
              title: const Text('Workout'),
              actions: [
                const Padding(
                  padding: EdgeInsets.symmetric(horizontal: 16),
                  child: Center(
                    child: Text(
                      'TIMER TEST',
                      style: TextStyle(
                        color: Colors.white,
                        fontSize: 16,
                      ),
                    ),
                  ),
                ),
              ],
            ),
          );
        }

        final finished = workout.completedAt != null;

        return Scaffold(
          appBar: AppBar(
            title: Text(workout.name),
            actions: [
              IconButton(
                onPressed: saveAsTemplate,
                icon: const Icon(Icons.bookmark_add_outlined),
                tooltip: 'Save as template',
              ),
              RestTimer(key: restTimerKey),
            ],
          ),
          body: StreamBuilder<List<WorkoutExercise>>(
            stream: widget.repository
                .watchWorkoutExercises(widget.workoutId),
            builder: (context, snapshot) {
              if (snapshot.connectionState ==
                  ConnectionState.waiting) {
                return const Center(
                  child: CircularProgressIndicator(),
                );
              }

              final exercises = snapshot.data ?? [];

              if (exercises.isEmpty) {
                return const Center(
                  child: Text(
                    'No exercises yet.\nTap "Add exercise" to get started.',
                    textAlign: TextAlign.center,
                  ),
                );
              }

              return ListView.builder(
                padding: const EdgeInsets.only(
                    left: 12,
                    right: 12,
                    top: 12,
                    bottom: 96
                ),
                itemCount: exercises.length,
                itemBuilder: (context, index) {
                  final exercise = exercises[index];

                  return Card(
                    margin: const EdgeInsets.only(bottom: 12),
                    child: Padding(
                      padding: const EdgeInsets.all(12),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Row(
                            mainAxisAlignment: MainAxisAlignment.spaceBetween,
                            children: [Text(
                              exercise.exerciseName,
                              style: Theme.of(context)
                                  .textTheme
                                  .titleMedium,
                            ),
                              IconButton(
                                onPressed: () async {
                                  await widget.repository.removeExerciseFromWorkout(exercise.id);
                                  debugPrint('Delete operation completed');
                                },
                                icon: const Icon(Icons.remove),
                                tooltip: 'Delete Exercise',
                              ),
                            ]
                          ),
                          const SizedBox(height: 4),
                          Text(
                            '${exercise.muscleGroup} · ${exercise.equipment}',
                            style: Theme.of(context)
                                .textTheme
                                .bodySmall,
                          ),
                          const Divider(),

                          StreamBuilder<List<WorkoutSet>>(
                            stream: widget.repository.watchSets(exercise.id),
                            builder: (context, setSnapshot) {
                              final sets = setSnapshot.data ?? [];

                              return Column(
                                children: [
                                  const Row(
                                    children: [
                                      SizedBox(width: 30, child: Text('Set')),
                                      Expanded(
                                        child: Text('Reps', textAlign: TextAlign.center),
                                      ),
                                      Expanded(
                                        child: Text('Weight', textAlign: TextAlign.center),
                                      ),
                                      SizedBox(width: 48, child: Text('Done')),
                                    ],
                                  ),
                                  const SizedBox(height: 8),

                                  ...sets.map((set) {
                                    return WorkoutSetRow(
                                      key: ValueKey(set.id),
                                      workoutSet: set,
                                      onCompleted: () {
                                        restTimerKey.currentState?.start();
                                      },
                                      onSave: (reps, weight, completed) {
                                        return widget.repository.updateSet(
                                          setId: set.id,
                                          reps: reps,
                                          weight: weight,
                                          isCompleted: completed,
                                        );
                                      },
                                    );
                                  }),

                                  if (!finished)
                                    Row(
                                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                                      children: [
                                        TextButton.icon(
                                          onPressed: () => addSet(exercise),
                                          icon: const Icon(Icons.add),
                                          label: const Text('Add set'),
                                        ),
                                        TextButton.icon(
                                          onPressed: () => deleteSet(exercise),
                                          icon: const Icon(Icons.remove),
                                          label: const Text('Delete set'),
                                        ),
                                      ],
                                    ),
                                ],
                              );
                            },
                          ),

                        ],
                      ),
                    ),
                  );
                },
              );
            },
          ),
          floatingActionButton: finished
              ? null
              : FloatingActionButton.extended(
            onPressed: addExercise,
            icon: const Icon(Icons.add),
            label: const Text('Add exercise'),
            heroTag: "addExercise",
          ),
          bottomNavigationBar: finished
              ? null
              : SafeArea(
            child: Padding(
              padding: const EdgeInsets.all(16),
              child: FilledButton(
                onPressed: busy ? null : finishWorkout,
                child: Text(
                  busy ? 'Finishing...' : 'Finish workout',
                ),
              ),
            ),
          ),
        );
      },
    );
  }


}
