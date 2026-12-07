import 'package:material_ui/material_ui.dart';

import '../models/session.dart';
import 'completed_session_listing_item.dart';

class CompletedSessionsListing extends StatelessWidget {
  const CompletedSessionsListing({
    required this.sessions,
    required this.onDelete,
    super.key,
  });

  final List<CompletedSession> sessions;
  final ValueChanged<CompletedSession> onDelete;

  @override
  Widget build(BuildContext context) {
    if (sessions.isEmpty) {
      return const Center(child: Text('No completed sessions yet.'));
    }
    return ListView.builder(
      padding: const EdgeInsets.symmetric(horizontal: 10),
      itemCount: sessions.length,
      itemBuilder: (context, index) {
        final session = sessions[index];
        return CompletedSessionListingItem(
          session: session,
          onDelete: () => onDelete(session),
        );
      },
    );
  }
}
