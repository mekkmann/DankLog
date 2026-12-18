
import 'package:flutter/material.dart';

import 'exercise_repository.dart';
import 'add_exercise_dialog.dart';

class ExerciseScreen extends StatefulWidget {
  final ExerciseRepository repository;

  const ExerciseScreen({
    super.key,
    required this.repository,
  });

  @override
  State<ExerciseScreen> createState() => _ExerciseScreenState();
}

class _ExerciseScreenState extends State<ExerciseScreen> {
  final TextEditingController searchController =
  TextEditingController();

  String selectedGroup = 'All';

  final List<String> groups = [
    'All',
    'Chest',
    'Back',
    'Shoulders',
    'Biceps',
    'Triceps',
    'Legs',
    'Glutes',
    'Core',
    'Cardio',
  ];

  @override
  void dispose() {
    searchController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text(
          'Exercise Library',
          style: TextStyle(fontWeight: FontWeight.bold),
        ),
      ),
      floatingActionButton: FloatingActionButton.extended(
        onPressed: () => showAddExerciseDialog(context),
        icon: const Icon(Icons.add),
        label: const Text('Add Exercise'),
      ),
      body: Column(
        children: [
          Padding(
            padding: const EdgeInsets.all(16),
            child: TextField(
              controller: searchController,
              onChanged: (_) => setState(() {}),
              decoration: InputDecoration(
                hintText: 'Search exercises...',
                prefixIcon: const Icon(Icons.search),
                filled: true,
                border: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(14),
                  borderSide: BorderSide.none,
                ),
              ),
            ),
          ),

          SizedBox(
            height: 45,
            child: ListView(
              scrollDirection: Axis.horizontal,
              padding: const EdgeInsets.symmetric(horizontal: 12),
              children: groups.map((group) {
                final selected = selectedGroup == group;

                return Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 4),
                  child: ChoiceChip(
                    label: Text(group),
                    selected: selected,
                    onSelected: (_) {
                      setState(() {
                        selectedGroup = group;
                      });
                    },
                  ),
                );
              }).toList(),
            ),
          ),

          const SizedBox(height: 8),

          Expanded(
            child: StreamBuilder(
              stream: widget.repository.watchExercises(),
              builder: (context, snapshot) {
                if (snapshot.hasError) {
                  return Center(
                    child: Text('Error: ${snapshot.error}'),
                  );
                }

                if (!snapshot.hasData) {
                  return const Center(
                    child: CircularProgressIndicator(),
                  );
                }

                final query = searchController.text.toLowerCase();

                final exercises = snapshot.data!.where((exercise) {
                  final matchesSearch =
                  exercise.name.toLowerCase().contains(query);

                  final matchesGroup =
                      selectedGroup == 'All' ||
                          exercise.muscleGroup == selectedGroup;

                  return matchesSearch && matchesGroup;
                }).toList();

                if (exercises.isEmpty) {
                  return const Center(
                    child: Text('No exercises found'),
                  );
                }

                return ListView.builder(
                  padding: const EdgeInsets.fromLTRB(16, 8, 16, 90),
                  itemCount: exercises.length,
                  itemBuilder: (context, index) {
                    final exercise = exercises[index];

                    return Card(
                      margin: const EdgeInsets.only(bottom: 8),
                      child: ListTile(
                        leading: CircleAvatar(
                          child: Icon(
                            Icons.fitness_center,
                            color: Theme.of(context)
                                .colorScheme
                                .primary,
                          ),
                        ),
                        title: Text(
                          exercise.name,
                          style: const TextStyle(
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                        subtitle: Text(
                          '${exercise.muscleGroup} · ${exercise.equipment}',
                        ),
                        trailing: exercise.isCustom
                            ? IconButton(
                          icon: const Icon(
                            Icons.delete_outline,
                          ),
                          onPressed: () async {
                            await widget.repository
                                .deleteExercise(exercise.id);
                          },
                        )
                            : null,
                      ),
                    );
                  },
                );
              },
            ),
          ),
        ],
      ),
    );
  }

  Future<void> showAddExerciseDialog(BuildContext context) async {
    final nameController = TextEditingController();
    final descriptionController = TextEditingController();

    String muscleGroup = 'Chest';
    String equipment = 'Dumbbell';

    try {
      await showDialog(
        context: context,
        builder: (dialogContext) {
          return AddExerciseDialog(repository: widget.repository,);
        },
      );
    } finally {
      nameController.dispose();
      descriptionController.dispose();
    }
  }

}
