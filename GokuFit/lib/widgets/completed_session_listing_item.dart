import 'package:material_ui/material_ui.dart';

import '../models/session.dart';

class CompletedSessionListingItem extends StatelessWidget {
  const CompletedSessionListingItem({
    required this.session,
    required this.onDelete,
    super.key,
  });

  final CompletedSession session;
  final VoidCallback onDelete;

  @override
  Widget build(BuildContext context) {
    final date = DateTime.tryParse(session.completedAt ?? '')?.toLocal();
    final dateText = date == null
        ? 'Date unavailable'
        : MaterialLocalizations.of(context).formatMediumDate(date);
    return Card(
      child: ListTile(
        title: Text(session.workoutName),
        subtitle: Text('${session.completedSets} sets · $dateText'),
        trailing: IconButton(
          tooltip: 'Delete session',
          onPressed: onDelete,
          icon: const Icon(Icons.delete_outline),
        ),
      ),
    );
  }
}
