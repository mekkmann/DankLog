
import 'package:drift/drift.dart';

import 'exercises.dart';
import 'workouts.dart';

class WorkoutExercises extends Table {
  IntColumn get id => integer().autoIncrement()();

  IntColumn get workoutId => integer().references(
    Workouts,
    #id,
    onDelete: KeyAction.cascade,
  )();

  IntColumn get exerciseId => integer().references(
    Exercises,
    #id,
  )();

  TextColumn get exerciseName =>
      text()();

  TextColumn get muscleGroup =>
      text()();

  TextColumn get equipment =>
      text()();

  IntColumn get sortOrder =>
      integer().withDefault(const Constant(0))();
}
