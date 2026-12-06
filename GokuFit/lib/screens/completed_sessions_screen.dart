import 'package:material_ui/material_ui.dart';

import '../data/app_database.dart';
import '../data/repositories/session_repository.dart';
import '../models/session.dart';
import '../widgets/completed_sessions_listing.dart';

class CompletedSessionsScreen extends StatefulWidget {
  const CompletedSessionsScreen({super.key});

  @override
  State<CompletedSessionsScreen> createState() =>
      _CompletedSessionsScreenState();
}

class _CompletedSessionsScreenState extends State<CompletedSessionsScreen> {
  late final SessionRepository _repository;
  late Future<List<CompletedSession>> _sessions;

  @override
  void initState() {
    super.initState();
    _repository = SessionRepository(AppDatabase.instance);
    _sessions = _repository.getCompletedSessions();
  }

  void _refresh() {
    setState(() {
      _sessions = _repository.getCompletedSessions();
    });
  }

  Future<void> _delete(CompletedSession session) async {
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (dialogContext) => AlertDialog(
        title: const Text('Delete session?'),
        content: Text(
          'Delete ${session.workoutName} and its recorded sets? This cannot be undone.',
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(dialogContext, false),
            child: const Text('Cancel'),
          ),
          TextButton(
            onPressed: () => Navigator.pop(dialogContext, true),
            child: const Text('Delete'),
          ),
        ],
      ),
    );
    if (confirmed != true) return;
    try {
      await _repository.deleteSession(session.id);
      if (mounted) _refresh();
    } catch (_) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Could not delete this session.')),
        );
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Completed sessions')),
      body: FutureBuilder<List<CompletedSession>>(
        future: _sessions,
        builder: (context, snapshot) {
          if (snapshot.hasError) {
            return Center(
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  const Text('Could not load completed sessions.'),
                  TextButton(onPressed: _refresh, child: const Text('Retry')),
                ],
              ),
            );
          }
          if (!snapshot.hasData) {
            return const Center(child: CircularProgressIndicator());
          }
          return CompletedSessionsListing(
            sessions: snapshot.data!,
            onDelete: _delete,
          );
        },
      ),
    );
  }
}
