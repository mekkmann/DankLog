
import 'package:drift/drift.dart';

import 'workout_exercises.dart';

class WorkoutSets extends Table {
  IntColumn get id => integer().autoIncrement()();

  IntColumn get workoutExerciseId => integer().references(
    WorkoutExercises,
    #id,
    onDelete: KeyAction.cascade,
  )();

  IntColumn get setNumber =>
      integer()();

  IntColumn get reps =>
      integer()();

  RealColumn get weight =>
      real().nullable()();

  BoolColumn get isCompleted =>
      boolean().withDefault(const Constant(true))();
}
