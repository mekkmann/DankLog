
import 'package:drift/drift.dart';

class Workouts extends Table {
  IntColumn get id => integer().autoIncrement()();

  TextColumn get name =>
      text().withDefault(const Constant('Workout'))();

  DateTimeColumn get startedAt =>
      dateTime().withDefault(currentDateAndTime)();

  DateTimeColumn get completedAt =>
      dateTime().nullable()();
}
