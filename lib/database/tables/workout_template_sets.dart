
import 'package:drift/drift.dart';

import 'workout_template_exercises.dart';

class WorkoutTemplateSets extends Table {
  IntColumn get id => integer().autoIncrement()();

  IntColumn get templateExerciseId => integer().references(
    WorkoutTemplateExercises,
    #id,
    onDelete: KeyAction.cascade,
  )();

  IntColumn get setNumber => integer()();

  IntColumn get reps => integer()();
}
