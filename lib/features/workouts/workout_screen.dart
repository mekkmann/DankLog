
import 'package:flutter/material.dart';
import 'package:intl/intl.dart';

import '../../database/app_database.dart';
import 'workout_repository.dart';
import 'active_workout_screen.dart';

import '../exercises/exercise_repository.dart';

class WorkoutScreen extends StatelessWidget {
  final WorkoutRepository repository;
  final ExerciseRepository exerciseRepository;

  const WorkoutScreen({
    super.key,
    required this.repository,
    required this.exerciseRepository,
  });

  Future<void> startWorkout(BuildContext context) async {
    final workoutId = await repository.startWorkout();

    if (!context.mounted) return;

    Navigator.push(
      context,
      MaterialPageRoute(
        builder: (_) => ActiveWorkoutScreen(
          workoutId: workoutId,
          repository: repository,
          exerciseRepository: exerciseRepository,
        ),
      ),
    );
  }

  void showTemplates(BuildContext context) {
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      showDragHandle: true,
      builder: (sheetContext) {
        return SafeArea(
          child: SizedBox(
            height: MediaQuery.of(sheetContext).size.height * 0.7,
            child: Column(
              children: [
                const Padding(
                  padding: EdgeInsets.all(16),
                  child: Text(
                    'Workout Templates',
                    style: TextStyle(
                      fontSize: 22,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                ),
                Expanded(
                  child: StreamBuilder(
                    stream: repository.watchTemplates(),
                    builder: (context, snapshot) {
                      if (snapshot.connectionState ==
                          ConnectionState.waiting) {
                        return const Center(
                          child: CircularProgressIndicator(),
                        );
                      }

                      final templates = snapshot.data ?? [];

                      if (templates.isEmpty) {
                        return const Center(
                          child: Text(
                            'No templates saved yet.\n'
                                'Save a workout as a template to see it here.',
                            textAlign: TextAlign.center,
                          ),
                        );
                      }

                      return ListView.builder(
                        itemCount: templates.length,
                        itemBuilder: (context, index) {
                          final template = templates[index];

                          return ListTile(
                            leading: const Icon(Icons.fitness_center),
                            title: Text(template.name),
                            trailing: Row(
                              mainAxisSize: MainAxisSize.min,
                              children: [
                                IconButton(
                                  icon: const Icon(Icons.delete_outline),
                                  tooltip: 'Delete template',
                                  onPressed: () async {
                                    final confirmed =
                                    await showDialog<bool>(
                                      context: context,
                                      builder: (dialogContext) =>
                                          AlertDialog(
                                            title: const Text('Delete template?'),
                                            content: Text(
                                              'Delete "${template.name}"?',
                                            ),
                                            actions: [
                                              TextButton(
                                                onPressed: () =>
                                                    Navigator.pop(
                                                      dialogContext,
                                                      false,
                                                    ),
                                                child: const Text('Cancel'),
                                              ),
                                              FilledButton(
                                                onPressed: () =>
                                                    Navigator.pop(
                                                      dialogContext,
                                                      true,
                                                    ),
                                                child: const Text('Delete'),
                                              ),
                                            ],
                                          ),
                                    );

                                    if (confirmed == true) {
                                      await repository.deleteTemplate(
                                        template.id,
                                      );
                                    }
                                  },
                                ),
                                const Icon(Icons.play_circle_outline),
                              ],
                            ),
                            onTap: () async {
                              Navigator.pop(sheetContext);

                              final workoutId =
                              await repository.startWorkoutFromTemplate(
                                template.id,
                              );

                              if (!context.mounted) return;

                              openWorkout(context, workoutId);
                            },
                          );
                        },
                      );
                    },
                  ),
                ),
              ],
            ),
          ),
        );
      },
    );
  }

  void openWorkout(BuildContext context, int workoutId) {
    Navigator.push(
      context,
      MaterialPageRoute(
        builder: (_) => ActiveWorkoutScreen(
          workoutId: workoutId,
          repository: repository,
          exerciseRepository: exerciseRepository,
        ),
      ),
    );
  }
  Widget _buildWorkoutCard(BuildContext context, Workout workout, bool finished) {
    return Card(
      child: ListTile(
        leading: const Icon(Icons.fitness_center),
        title: Text(workout.name),
        subtitle: Text(
          '${DateFormat('dd/MM/yyyy - HH:mm').format(workout.startedAt.toLocal())}'
              '${finished ? '\nCompleted' : '\nIn progress'}',
        ),
        isThreeLine: true,
        trailing: const Icon(Icons.chevron_right),
        onTap: () => openWorkout(context, workout.id),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('DankLog: Workouts', style: TextStyle(fontWeight: FontWeight.bold),)
        ,

        actions: [
          IconButton(
            onPressed: () => showTemplates(context),
            icon: const Icon(Icons.bookmarks_outlined),
            tooltip: 'Workout templates',
          ),
        ],
      ),
      body: StreamBuilder(
        stream: repository.watchWorkouts(),
        builder: (context, snapshot) {
          if (snapshot.connectionState == ConnectionState.waiting) {
            return const Center(
              child: CircularProgressIndicator(),
            );
          }

          final workouts = snapshot.data ?? [];

          if (workouts.isEmpty) {
            return const Center(
              child: Text(
                'No workouts yet.\nStart your first workout!',
                textAlign: TextAlign.center,
              ),
            );
          }

          final inProgressWorkouts = workouts.where((w) => w.completedAt == null).toList();
          final completedWorkouts = workouts.where((w) => w.completedAt != null).toList();

          return ListView(
            padding: const EdgeInsets.all(16),
            children: [
              if (inProgressWorkouts.isNotEmpty) ...[
                const Padding(
                  padding: EdgeInsets.only(bottom: 8),
                  child: Text(
                    'In Progress',
                    style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
                  ),
                ),
                ...inProgressWorkouts.map((workout) => _buildWorkoutCard(context, workout, false)),
                const SizedBox(height: 16),
              ],
              if (completedWorkouts.isNotEmpty) ...[
                const Padding(
                  padding: EdgeInsets.only(bottom: 8),
                  child: Text(
                    'Completed',
                    style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
                  ),
                ),
                ...completedWorkouts.map((workout) => _buildWorkoutCard(context, workout, true)),
              ],
            ],
          );
        },
      ),
      floatingActionButton: StreamBuilder<bool>(
        stream: repository.watchHasActiveWorkout(),
        builder: (context, snapshot) {
          final hasActiveWorkout = snapshot.data ?? false;

          return FloatingActionButton.extended(
            onPressed: hasActiveWorkout
                ? null
                : () => startWorkout(context),
            backgroundColor: hasActiveWorkout
                ? Colors.grey.shade800
                : Theme.of(context).colorScheme.primary,
            foregroundColor: hasActiveWorkout
                ? Colors.grey.shade500
                : Theme.of(context).colorScheme.onPrimary,
            icon: hasActiveWorkout
                ? null
                : const Icon(Icons.add),
            label: hasActiveWorkout
                ? const Text('Workout in progress')
                : const Text('New workout'),
            heroTag: "newWorkout",
          );
          },
      ),
    );
  }
}
