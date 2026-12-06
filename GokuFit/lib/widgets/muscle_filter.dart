import 'package:material_ui/material_ui.dart';

import '../models/muscle_groups.dart';

class MuscleFilter extends StatelessWidget {
  const MuscleFilter({
    required this.selectedMuscle,
    required this.onChanged,
    super.key,
  });

  final String? selectedMuscle;
  final ValueChanged<String?> onChanged;

  @override
  Widget build(BuildContext context) => DropdownButtonFormField<String?>(
    initialValue: selectedMuscle,
    decoration: const InputDecoration(labelText: 'Target muscle'),
    items: [
      const DropdownMenuItem<String?>(value: null, child: Text('All muscles')),
      ...muscleGroups.map(
        (muscle) =>
            DropdownMenuItem<String?>(value: muscle, child: Text(muscle)),
      ),
    ],
    onChanged: onChanged,
  );
}
