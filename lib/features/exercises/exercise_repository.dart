
import 'package:drift/drift.dart';

import '../../database/app_database.dart';

class ExerciseRepository {
  final AppDatabase db;

  ExerciseRepository(this.db);

  // Watch exercises and keep them alphabetically sorted.
  Stream<List<Exercise>> watchExercises() {
    return (db.select(db.exercises)
      ..where((e) => e.isArchived.equals(false))
      ..orderBy([
            (e) => OrderingTerm.asc(e.name),
      ]))
        .watch();
  }

  // Add a custom exercise.
  Future<void> addExercise({
    required String name,
    required String muscleGroup,
    required String equipment,
    String description = '',
  }) async {
    await db.into(db.exercises).insert(
      ExercisesCompanion.insert(
        name: name.trim(),
        muscleGroup: muscleGroup,
        equipment: equipment,
        description: Value(description.trim()),
        isCustom: const Value(true),
      ),
    );
  }

  // Delete an exercise.
  Future<void> deleteExercise(int id) async {
    await (db.update(db.exercises)
      ..where((e) => e.id.equals(id)))
        .write(
      const ExercisesCompanion(
        isArchived: Value(true),
      ),
    );
  }

  // TODO: WAY TO UPDATE STARTER EXERCISE LIBRARY
  // Insert the starter exercise library and any missing default exercises
  Future<void> seedDefaults() async {
    final existing = await db.select(db.exercises).get();
    final existingNames = existing.map((e) => e.name.toLowerCase()).toSet();

    final defaults = [
      ['Bench Press', 'Chest', 'Barbell'],
      ['Incline Dumbbell Press', 'Chest', 'Dumbbell'],
      ['Push-ups', 'Chest', 'Bodyweight'],
      ['Chest Fly', 'Chest', 'Machine'],
      ['Pull-ups', 'Back', 'Bodyweight'],
      ['Lat Pulldown', 'Back', 'Cable'],
      ['Barbell Row', 'Back', 'Barbell'],
      ['Seated Cable Row', 'Back', 'Cable'],
      ['Shoulder Press', 'Shoulders', 'Dumbbell'],
      ['Lateral Raises', 'Shoulders', 'Dumbbell'],
      ['Face Pulls', 'Shoulders', 'Cable'],
      ['Bicep Curls', 'Biceps', 'Dumbbell'],
      ['Hammer Curls', 'Biceps', 'Dumbbell'],
      ['Triceps Pushdown', 'Triceps', 'Cable'],
      ['Squats', 'Legs', 'Barbell'],
      ['Leg Press', 'Legs', 'Machine'],
      ['Leg Extension', 'Legs', 'Machine'],
      ['Leg Curl', 'Legs', 'Machine'],
      ['Romanian Deadlift', 'Legs', 'Barbell'],
      ['Hip Thrust', 'Glutes', 'Barbell'],
      ['Plank', 'Core', 'Bodyweight'],
      ['Crunches', 'Core', 'Bodyweight'],
      ['Treadmill', 'Cardio', 'Other'],
      ['Cycling', 'Cardio', 'Other'],
      ['Deadlift', 'Back', 'Barbell'],
      ['Dumbbell Row', 'Back', 'Dumbbell'],
      ['Overhead Press', 'Shoulders', 'Barbell'],
      ['Dips', 'Chest', 'Bodyweight'],
      ['Barbell Curl', 'Biceps', 'Barbell'],
      ['Overhead Triceps Extension', 'Triceps', 'Cable'],
      ['Skull Crushers', 'Triceps', 'Barbell'],
      ['Walking Lunges', 'Legs', 'Dumbbell'],
      ['Bulgarian Split Squat', 'Legs', 'Dumbbell'],
      ['Calf Raises', 'Legs', 'Machine'],
      ['Hanging Leg Raises', 'Core', 'Bodyweight'],
      ['Cable Crunch', 'Core', 'Cable'],
      ['Rowing Machine', 'Cardio', 'Other'],
      ['Stair Climber', 'Cardio', 'Other'],
      ['Dumbbell Press', 'Chest', 'Dumbbell'],
    ];

    final missingDefaults = defaults
        .where((item) => !existingNames.contains(item[0].toLowerCase()))
        .toList();

    if (missingDefaults.isEmpty) return;

    await db.batch((batch) {
      batch.insertAll(
        db.exercises,
        missingDefaults.map(
              (item) => ExercisesCompanion.insert(
            name: item[0],
            muscleGroup: item[1],
            equipment: item[2],
          ),
        ).toList(),
      );
    });
  }
}
