
import 'package:drift/drift.dart';
import 'package:drift_flutter/drift_flutter.dart';

import 'tables/exercises.dart';
import 'tables/workouts.dart';
import 'tables/workout_exercises.dart';
import 'tables/workout_sets.dart';
import 'tables/workout_templates.dart';
import 'tables/workout_template_exercises.dart';
import 'tables/workout_template_sets.dart';

part 'app_database.g.dart';

@DriftDatabase(
  tables: [
    Exercises,
    Workouts,
    WorkoutExercises,
    WorkoutSets,
    WorkoutTemplates,
    WorkoutTemplateExercises,
    WorkoutTemplateSets,
  ],
)
class AppDatabase extends _$AppDatabase {
  AppDatabase() : super(_openConnection());

  @override
  int get schemaVersion => 5;

  @override
  MigrationStrategy get migration => MigrationStrategy(
    onUpgrade: (migrator, from, to) async {
      if (from < 2) {
        await migrator.addColumn(
          exercises,
          exercises.isArchived as GeneratedColumn<Object>,
        );
      }

      if (from < 3) {
        await migrator.createTable(workouts);
        await migrator.createTable(workoutExercises);
        await migrator.createTable(workoutSets);
      }

      if (from < 4) {
        await migrator.createTable(workoutTemplates);
        await migrator.createTable(workoutTemplateExercises);
      }

      if (from < 5) {
        await migrator.createTable(workoutTemplateSets);
      }
    },
  );

  static QueryExecutor _openConnection() {
    return driftDatabase(
      name: 'danklog_database',
    );
  }
}
