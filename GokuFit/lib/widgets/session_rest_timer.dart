import 'dart:async';

import 'package:material_ui/material_ui.dart';

import '../models/session.dart';
import '../state/session_controller.dart';

class SessionRestTimer extends StatefulWidget {
  const SessionRestTimer({required this.session, super.key});

  final WorkoutSession session;

  @override
  State<SessionRestTimer> createState() => _SessionRestTimerState();
}

class _SessionRestTimerState extends State<SessionRestTimer> {
  late DateTime _now;
  Timer? _ticker;
  String? _clearingStartedAt;

  @override
  void initState() {
    super.initState();
    _now = DateTime.now();
    _ticker = Timer.periodic(const Duration(seconds: 1), (_) {
      if (mounted) setState(() => _now = DateTime.now());
    });
  }

  @override
  void didUpdateWidget(covariant SessionRestTimer oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.session.restStartedAt != widget.session.restStartedAt) {
      _clearingStartedAt = null;
    }
  }

  @override
  void dispose() {
    _ticker?.cancel();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final startedAtText = widget.session.restStartedAt;
    final duration = widget.session.restDurationSeconds;
    if (startedAtText == null || duration <= 0) return const SizedBox.shrink();

    final startedAt = DateTime.tryParse(startedAtText)?.toLocal();
    if (startedAt == null) return const SizedBox.shrink();
    final remaining = (duration - _now.difference(startedAt).inSeconds).clamp(
      0,
      duration,
    );
    if (remaining == 0 && _clearingStartedAt != startedAtText) {
      _clearingStartedAt = startedAtText;
      WidgetsBinding.instance.addPostFrameCallback((_) {
        unawaited(sessionController.clearExpiredRest());
      });
    }

    return Material(
      elevation: 8,
      borderRadius: BorderRadius.circular(12),
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 10),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Row(
              children: [
                const Text('REST'),
                const Spacer(),
                Text(
                  '${remaining ~/ 60}:${(remaining % 60).toString().padLeft(2, '0')}',
                  style: Theme.of(context).textTheme.titleMedium,
                ),
                TextButton(
                  onPressed: remaining == 0
                      ? null
                      : () => unawaited(sessionController.skipRest()),
                  child: const Text('Skip'),
                ),
              ],
            ),
            LinearProgressIndicator(value: remaining / duration),
          ],
        ),
      ),
    );
  }
}
