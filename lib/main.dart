
import 'package:flutter/material.dart';

import 'database/app_database.dart';
import 'features/exercises/exercise_repository.dart';
import 'features/exercises/exercise_screen.dart';
import 'features/workouts/workout_repository.dart';
import 'features/workouts/workout_screen.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();

  final database = AppDatabase();

  final exerciseRepository = ExerciseRepository(database);
  final workoutRepository = WorkoutRepository(database);

  await exerciseRepository.seedDefaults();

  runApp(
    DankLogApp(
      exerciseRepository: exerciseRepository,
      workoutRepository: workoutRepository,
    ),
  );
}

class DankLogApp extends StatelessWidget {
  final ExerciseRepository exerciseRepository;
  final WorkoutRepository workoutRepository;

  const DankLogApp({
    super.key,
    required this.exerciseRepository,
    required this.workoutRepository,
  });

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'DankLog',
      debugShowCheckedModeBanner: false,

      theme: ThemeData(
        brightness: Brightness.dark,
        colorScheme: ColorScheme.fromSeed(
          seedColor: Colors.lightGreen,
          brightness: Brightness.dark,
        ),
        useMaterial3: true,
        scaffoldBackgroundColor: const Color(0xFF17191C),
      ),

      home: MainNavigation(
        workoutRepository: workoutRepository,
        exerciseRepository: exerciseRepository,
      ),
    );
  }
}

class MainNavigation extends StatefulWidget {
  final ExerciseRepository exerciseRepository;
  final WorkoutRepository workoutRepository;

  const MainNavigation({
    super.key,
    required this.exerciseRepository,
    required this.workoutRepository,
  });

  @override
  State<MainNavigation> createState() => _MainNavigationState();
}

class _MainNavigationState extends State<MainNavigation> {
  int selectedIndex = 0;

  @override
  Widget build(BuildContext context) {
    final screens = [
      WorkoutScreen(
        repository: widget.workoutRepository,
        exerciseRepository: widget.exerciseRepository,
      ),
      ExerciseScreen(
        repository: widget.exerciseRepository,
      ),

    ];

    return Scaffold(
      body: IndexedStack(
        index: selectedIndex,
        children: screens,
      ),
      bottomNavigationBar: NavigationBar(
        selectedIndex: selectedIndex,
        onDestinationSelected: (index) {
          setState(() {
            selectedIndex = index;
          });
        },
        destinations: const [

          NavigationDestination(
            icon: Icon(Icons.history_outlined),
            selectedIcon: Icon(Icons.history),
            label: 'Workouts',
          ),
          NavigationDestination(
            icon: Icon(Icons.fitness_center_outlined),
            selectedIcon: Icon(Icons.fitness_center),
            label: 'Exercises',
          ),
        ],
      ),
    );
  }
}
