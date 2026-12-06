import 'dart:async';

import 'package:material_ui/material_ui.dart';

import '../models/exercise.dart';

class WorkoutExercisePicker extends StatefulWidget {
  const WorkoutExercisePicker({
    required this.exercises,
    required this.onAdd,
    super.key,
  });

  final List<Exercise> exercises;
  final ValueChanged<Exercise> onAdd;

  @override
  State<WorkoutExercisePicker> createState() => _WorkoutExercisePickerState();
}

class _WorkoutExercisePickerState extends State<WorkoutExercisePicker> {
  final _searchController = TextEditingController();
  Timer? _debounce;
  String _query = '';

  @override
  void dispose() {
    _debounce?.cancel();
    _searchController.dispose();
    super.dispose();
  }

  void _onSearchChanged(String value) {
    _debounce?.cancel();
    _debounce = Timer(const Duration(milliseconds: 300), () {
      if (mounted) setState(() => _query = value.trim().toLowerCase());
    });
  }

  @override
  Widget build(BuildContext context) {
    if (widget.exercises.isEmpty) {
      return const Padding(
        padding: EdgeInsets.symmetric(vertical: 12),
        child: Text('Add exercises to your library first.'),
      );
    }

    final filteredExercises = widget.exercises.where((exercise) {
      return exercise.name.toLowerCase().contains(_query) ||
          exercise.muscle.toLowerCase().contains(_query);
    }).toList();

    return Column(
      children: [
        TextField(
          controller: _searchController,
          onChanged: _onSearchChanged,
          decoration: const InputDecoration(
            labelText: 'Search exercises',
            prefixIcon: Icon(Icons.search),
          ),
        ),
        ...filteredExercises.map(
          (exercise) => ListTile(
            title: Text(exercise.name),
            subtitle: Text(exercise.muscle),
            trailing: IconButton(
              tooltip: 'Add ${exercise.name}',
              onPressed: () => widget.onAdd(exercise),
              icon: const Icon(Icons.add),
            ),
            onTap: () => widget.onAdd(exercise),
          ),
        ),
        if (filteredExercises.isEmpty)
          const Padding(
            padding: EdgeInsets.symmetric(vertical: 12),
            child: Text('No exercises match your search.'),
          ),
      ],
    );
  }
}
