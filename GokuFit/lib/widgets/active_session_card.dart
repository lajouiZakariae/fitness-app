import 'package:material_ui/material_ui.dart';

import '../models/session.dart';

class ActiveSessionCard extends StatelessWidget {
  const ActiveSessionCard({
    required this.session,
    required this.onResume,
    super.key,
  });

  final WorkoutSession session;
  final VoidCallback onResume;

  @override
  Widget build(BuildContext context) {
    final progress = session.totalSets == 0
        ? 0.0
        : session.completedSets / session.totalSets;
    return Card(
      child: ListTile(
        onTap: onResume,
        title: Text(session.workoutName),
        subtitle: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              '${session.completedSets} of ${session.totalSets} sets completed',
            ),
            const SizedBox(height: 8),
            LinearProgressIndicator(value: progress),
          ],
        ),
        trailing: const Icon(Icons.chevron_right),
      ),
    );
  }
}
