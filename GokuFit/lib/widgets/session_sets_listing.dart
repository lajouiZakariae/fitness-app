import 'package:material_ui/material_ui.dart';

import '../models/session.dart';
import 'session_set_listing_item.dart';

class SessionSetsListing extends StatelessWidget {
  const SessionSetsListing({
    required this.exercise,
    required this.editable,
    required this.repsControllerFor,
    required this.weightControllerFor,
    required this.onRepsSave,
    required this.onWeightSave,
    required this.onToggle,
    super.key,
  });

  final SessionExercise exercise;
  final bool editable;
  final TextEditingController Function(SessionSet) repsControllerFor;
  final TextEditingController Function(SessionSet) weightControllerFor;
  final ValueChanged<SessionSet> onRepsSave;
  final ValueChanged<SessionSet> onWeightSave;
  final ValueChanged<SessionSet> onToggle;

  @override
  Widget build(BuildContext context) {
    return Column(
      children: exercise.sets
          .map(
            (set) => SessionSetListingItem(
              key: ValueKey(set.id),
              set: set,
              editable: editable,
              repsController: repsControllerFor(set),
              weightController: weightControllerFor(set),
              onRepsSave: () => onRepsSave(set),
              onWeightSave: () => onWeightSave(set),
              onToggle: (_) => onToggle(set),
            ),
          )
          .toList(growable: false),
    );
  }
}
