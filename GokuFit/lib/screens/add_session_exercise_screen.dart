import 'dart:async';

import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../data/app_database.dart';
import '../data/repositories/exercise_repository.dart';
import '../models/exercise.dart';
import '../state/session_controller.dart';
import '../widgets/exercise_picker_listing.dart';
import '../widgets/exercise_search_bar.dart';
import '../widgets/muscle_filter.dart';

class AddSessionExerciseScreen extends StatefulWidget {
  const AddSessionExerciseScreen({
    required this.sessionId,
    this.replaceSessionExerciseId,
    super.key,
  });

  final int sessionId;
  final int? replaceSessionExerciseId;

  @override
  State<AddSessionExerciseScreen> createState() =>
      _AddSessionExerciseScreenState();
}

class _AddSessionExerciseScreenState extends State<AddSessionExerciseScreen> {
  late final ExerciseRepository _repository;
  late Future<List<Exercise>> _exercises;
  Timer? _debounce;
  String _search = '';
  String? _muscle;
  String? _error;
  bool _saving = false;

  bool get _replacing => widget.replaceSessionExerciseId != null;

  @override
  void initState() {
    super.initState();
    _repository = ExerciseRepository(AppDatabase.instance);
    _exercises = _load();
  }

  @override
  void dispose() {
    _debounce?.cancel();
    super.dispose();
  }

  Future<List<Exercise>> _load() =>
      _repository.getAllExercises(search: _search, targetMuscle: _muscle);

  void _refresh() => setState(() => _exercises = _load());

  void _searchChanged(String value) {
    _debounce?.cancel();
    _debounce = Timer(const Duration(milliseconds: 500), () {
      if (!mounted) return;
      _search = value;
      _refresh();
    });
  }

  Future<void> _choose(Exercise exercise) async {
    final session = sessionController.session;
    if (session == null ||
        session.id != widget.sessionId ||
        !session.isInProgress) {
      setState(() => _error = 'This workout session is no longer available.');
      return;
    }
    setState(() {
      _saving = true;
      _error = null;
    });
    try {
      if (_replacing) {
        await sessionController.replaceExercise(
          widget.replaceSessionExerciseId!,
          exercise,
        );
      } else {
        await sessionController.addExercise(widget.sessionId, exercise);
      }
      if (mounted) context.pop(true);
    } catch (_) {
      if (mounted) setState(() => _error = 'Could not update this workout.');
    } finally {
      if (mounted) setState(() => _saving = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text(_replacing ? 'Change exercise' : 'Add exercise'),
      ),
      body: Column(
        children: [
          Padding(
            padding: const EdgeInsets.all(16),
            child: Column(
              children: [
                ExerciseSearchBar(onChanged: _searchChanged),
                const SizedBox(height: 8),
                MuscleFilter(
                  selectedMuscle: _muscle,
                  onChanged: (value) {
                    _muscle = value;
                    _refresh();
                  },
                ),
                if (_error != null)
                  Padding(
                    padding: const EdgeInsets.only(top: 8),
                    child: Text(
                      _error!,
                      style: TextStyle(
                        color: Theme.of(context).colorScheme.error,
                      ),
                    ),
                  ),
              ],
            ),
          ),
          Expanded(
            child: FutureBuilder<List<Exercise>>(
              future: _exercises,
              builder: (context, snapshot) {
                if (snapshot.hasError) {
                  return const Center(child: Text('Could not load exercises.'));
                }
                if (!snapshot.hasData) {
                  return const Center(child: CircularProgressIndicator());
                }
                return ExercisePickerListing(
                  exercises: snapshot.data!,
                  enabled: !_saving,
                  hasAnyExercises: _muscle == null && _search.isEmpty
                      ? snapshot.data!.isNotEmpty
                      : true,
                  onChoose: _choose,
                );
              },
            ),
          ),
        ],
      ),
    );
  }
}
