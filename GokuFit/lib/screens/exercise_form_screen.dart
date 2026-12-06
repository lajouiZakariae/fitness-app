import 'package:material_ui/material_ui.dart';
import 'package:sqflite/sqflite.dart';

import '../data/app_database.dart';
import '../data/repositories/exercise_repository.dart';
import '../models/exercise.dart';
import '../models/muscle_groups.dart';

class ExerciseFormScreen extends StatefulWidget {
  const ExerciseFormScreen({this.exercise, super.key});

  final Exercise? exercise;

  @override
  State<ExerciseFormScreen> createState() => _ExerciseFormScreenState();
}

class _ExerciseFormScreenState extends State<ExerciseFormScreen> {
  final _formKey = GlobalKey<FormState>();
  late final TextEditingController _nameController;
  late final ExerciseRepository _repository;
  late String _muscle;
  bool _saving = false;

  bool get _isEditing => widget.exercise != null;

  @override
  void initState() {
    super.initState();
    _nameController = TextEditingController(text: widget.exercise?.name ?? '');
    _muscle = widget.exercise?.muscle ?? muscleGroups.first;
    _repository = ExerciseRepository(AppDatabase.instance);
  }

  @override
  void dispose() {
    _nameController.dispose();
    super.dispose();
  }

  Future<void> _save() async {
    if (!_formKey.currentState!.validate()) return;
    setState(() => _saving = true);
    try {
      final name = _nameController.text.trim();
      if (_isEditing) {
        await _repository.updateExercise(
          id: widget.exercise!.id,
          name: name,
          muscle: _muscle,
        );
      } else {
        await _repository.createExercise(name: name, muscle: _muscle);
      }
      if (mounted) Navigator.of(context).pop(true);
    } on DatabaseException catch (error) {
      if (!mounted) return;
      final isDuplicate = error.isUniqueConstraintError();
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(
            isDuplicate
                ? 'An exercise with this name already exists.'
                : 'Could not save the exercise.',
          ),
        ),
      );
    } finally {
      if (mounted) setState(() => _saving = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text(_isEditing ? 'Edit exercise' : 'Add exercise'),
      ),
      body: Padding(
        padding: const EdgeInsets.all(16),
        child: Form(
          key: _formKey,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              TextFormField(
                controller: _nameController,
                autofocus: true,
                textCapitalization: TextCapitalization.words,
                decoration: const InputDecoration(labelText: 'Exercise name'),
                validator: (value) => value == null || value.trim().isEmpty
                    ? 'Enter an exercise name.'
                    : null,
              ),
              const SizedBox(height: 16),
              DropdownButtonFormField<String>(
                initialValue: _muscle,
                decoration: const InputDecoration(labelText: 'Target muscle'),
                items: muscleGroups
                    .map(
                      (muscle) =>
                          DropdownMenuItem(value: muscle, child: Text(muscle)),
                    )
                    .toList(),
                onChanged: (value) {
                  if (value != null) setState(() => _muscle = value);
                },
              ),
              const SizedBox(height: 24),
              FilledButton(
                onPressed: _saving ? null : _save,
                child: Text(_saving ? 'Saving…' : 'Save exercise'),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
