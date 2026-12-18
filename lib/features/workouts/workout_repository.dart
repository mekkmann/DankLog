
import 'package:drift/drift.dart';

import '../../database/app_database.dart';

class WorkoutRepository {
  final AppDatabase db;

  WorkoutRepository(this.db);

  // Start a new workout and return its database ID.
  Future<int> startWorkout({String name = 'Workout'}) async {
    return db.into(db.workouts).insert(
      WorkoutsCompanion.insert(
        name: Value(name.trim().isEmpty ? 'Workout' : name.trim()),
      ),
    );
  }

  // Watch all workouts, newest first.
  Stream<List<Workout>> watchWorkouts() {
    return (db.select(db.workouts)
      ..orderBy([
            (w) => OrderingTerm.desc(w.startedAt),
      ]))
        .watch();
  }

  // Add an exercise to a workout.
  // The name and other details are saved as snapshots for history.
  Future<int> addExercise({
    required int workoutId,
    required Exercise exercise,
    int sortOrder = 0,
  }) async {
    return db.into(db.workoutExercises).insert(
      WorkoutExercisesCompanion.insert(
        workoutId: workoutId,
        exerciseId: exercise.id,
        exerciseName: exercise.name,
        muscleGroup: exercise.muscleGroup,
        equipment: exercise.equipment,
        sortOrder: Value(sortOrder),
      ),
    );
  }

  // Watch the exercises belonging to a workout.
  Stream<List<WorkoutExercise>> watchWorkoutExercises(int workoutId) {
    return (db.select(db.workoutExercises)
      ..where((e) => e.workoutId.equals(workoutId))
      ..orderBy([
            (e) => OrderingTerm.asc(e.sortOrder),
      ]))
        .watch();
  }

  // Add a set to a workout exercise.
  Future<int> addSet({
    required int workoutExerciseId,
    required int setNumber,
    required int reps,
    double? weight,
    bool isCompleted = true,
  }) async {
    return db.into(db.workoutSets).insert(
      WorkoutSetsCompanion.insert(
        workoutExerciseId: workoutExerciseId,
        setNumber: setNumber,
        reps: reps,
        weight: Value(weight),
        isCompleted: Value(isCompleted),
      ),
    );
  }

  // Delete a set from a workout exercise.
  Future<void> deleteSet(int setId) async {
    await (db.delete(db.workoutSets)
      ..where((s) => s.id.equals(setId)))
        .go();
  }

  // Watch the sets belonging to one workout exercise.
  Stream<List<WorkoutSet>> watchSets(int workoutExerciseId) {
    return (db.select(db.workoutSets)
      ..where((s) => s.workoutExerciseId.equals(workoutExerciseId))
      ..orderBy([
            (s) => OrderingTerm.asc(s.setNumber),
      ]))
        .watch();
  }

  // Update an existing set.
  Future<void> updateSet({
    required int setId,
    required int reps,
    double? weight,
    required bool isCompleted,
  }) async {
    await (db.update(db.workoutSets)
      ..where((s) => s.id.equals(setId)))
        .write(
      WorkoutSetsCompanion(
        reps: Value(reps),
        weight: Value(weight),
        isCompleted: Value(isCompleted),
      ),
    );
  }

  // Finish a workout.
  Future<void> finishWorkout(int workoutId) async {
    await (db.update(db.workouts)
      ..where((w) => w.id.equals(workoutId)))
        .write(
      WorkoutsCompanion(
        completedAt: Value(DateTime.now()),
      ),
    );
  }

  // Is the workout already completed.
  Future<Workout?> getWorkout(int workoutId) {
    return (db.select(db.workouts)
      ..where((w) => w.id.equals(workoutId)))
        .getSingleOrNull();
  }


  Future<int> saveTemplate({
    required int workoutId,
    required String name,
  }) async {
    return db.transaction(() async {
      final exercises = await (db.select(db.workoutExercises)
        ..where((e) => e.workoutId.equals(workoutId))
        ..orderBy([(e) => OrderingTerm.asc(e.sortOrder)]))
          .get();

      final templateId = await db.into(db.workoutTemplates).insert(
        WorkoutTemplatesCompanion.insert(
          name: name.trim(),
        ),
      );

      for (final exercise in exercises) {
        final templateExerciseId =
        await db.into(db.workoutTemplateExercises).insert(
          WorkoutTemplateExercisesCompanion.insert(
            templateId: templateId,
            exerciseId: exercise.exerciseId,
            exerciseName: exercise.exerciseName,
            muscleGroup: exercise.muscleGroup,
            equipment: exercise.equipment,
            sortOrder: Value(exercise.sortOrder),
          ),
        );

        // Get all sets belonging to this exercise.
        final sets = await (db.select(db.workoutSets)
          ..where((s) =>
              s.workoutExerciseId.equals(exercise.id))
          ..orderBy([(s) => OrderingTerm.asc(s.setNumber)]))
            .get();

        // Save set number and reps, without weight.
        for (final set in sets) {
          await db.into(db.workoutTemplateSets).insert(
            WorkoutTemplateSetsCompanion.insert(
              templateExerciseId: templateExerciseId,
              setNumber: set.setNumber,
              reps: set.reps,
            ),
          );
        }
      }

      return templateId;
    });
  }

  Stream<List<WorkoutTemplate>> watchTemplates() {
    return (db.select(db.workoutTemplates)
      ..orderBy([(t) => OrderingTerm.asc(t.name)]))
        .watch();
  }

  Future<void> deleteTemplate(int templateId) async {
    await (db.delete(db.workoutTemplates)
      ..where((t) => t.id.equals(templateId)))
        .go();
  }
  Future<void> removeExerciseFromWorkout(int workoutExerciseId) async {
    await (db.delete(db.workoutExercises)
      ..where((e) => e.id.equals(workoutExerciseId)))
        .go();
  }
  Stream<bool> watchHasActiveWorkout() {
    return (db.select(db.workouts)
        ..where((w) => w.completedAt.isNull()))
        .watch()
        .map((workouts) => workouts.isNotEmpty);
  }
  Future<int> startWorkoutFromTemplate(int templateId) async {
    return db.transaction(() async {
      final template = await (db.select(db.workoutTemplates)
        ..where((t) => t.id.equals(templateId)))
          .getSingle();

      final templateExercises =
      await (db.select(db.workoutTemplateExercises)
        ..where((e) => e.templateId.equals(templateId))
        ..orderBy([(e) => OrderingTerm.asc(e.sortOrder)]))
          .get();

      final workoutId = await db.into(db.workouts).insert(
        WorkoutsCompanion.insert(
          name: Value(template.name),
        ),
      );

      for (final exercise in templateExercises) {
        final workoutExerciseId =
        await db.into(db.workoutExercises).insert(
          WorkoutExercisesCompanion.insert(
            workoutId: workoutId,
            exerciseId: exercise.exerciseId,
            exerciseName: exercise.exerciseName,
            muscleGroup: exercise.muscleGroup,
            equipment: exercise.equipment,
            sortOrder: Value(exercise.sortOrder),
          ),
        );

        // Retrieve the saved template sets.
        final sets = await (db.select(db.workoutTemplateSets)
          ..where((s) =>
              s.templateExerciseId.equals(exercise.id))
          ..orderBy([(s) => OrderingTerm.asc(s.setNumber)]))
            .get();

        // Recreate the sets with reps but no weight.
        for (final set in sets) {
          await db.into(db.workoutSets).insert(
            WorkoutSetsCompanion.insert(
              workoutExerciseId: workoutExerciseId,
              setNumber: set.setNumber,
              reps: set.reps,
              weight: const Value(null),
              isCompleted: const Value(false),
            ),
          );
        }
      }

      return workoutId;
    });
  }

}
