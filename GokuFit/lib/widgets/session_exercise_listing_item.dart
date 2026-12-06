import 'package:material_ui/material_ui.dart';

import '../models/session.dart';

class SessionExerciseListingItem extends StatefulWidget {
  const SessionExerciseListingItem({
    required this.exercise,
    required this.onOpen,
    required this.onReplace,
    required this.onRemove,
    super.key,
  });

  final SessionExercise exercise;
  final VoidCallback onOpen;
  final VoidCallback onReplace;
  final VoidCallback onRemove;

  @override
  State<SessionExerciseListingItem> createState() =>
      _SessionExerciseListingItemState();
}

class _SessionExerciseListingItemState
    extends State<SessionExerciseListingItem> {
  static const _actionWidth = 64.0;
  static const _maxSwipe = _actionWidth * 0.9;
  static const _confirmSwipe = _maxSwipe * 0.8;

  double _offset = 0;
  bool _dragging = false;

  void _finishSwipe() {
    final shouldConfirm = _offset >= _confirmSwipe;
    setState(() {
      _dragging = false;
      _offset = 0;
    });
    if (shouldConfirm) widget.onRemove();
  }

  @override
  Widget build(BuildContext context) {
    final completed = widget.exercise.sets.where((set) => set.completed).length;
    final colors = Theme.of(context).colorScheme;

    return Container(
      decoration: BoxDecoration(
        color: colors.error,
        borderRadius: const BorderRadius.all(Radius.circular(12)),
      ),
      child: Stack(
        alignment: Alignment.centerLeft,
        children: [
          Positioned.fill(
            child: Align(
              alignment: Alignment.centerLeft,
              child: Container(
                width: _actionWidth,
                decoration: BoxDecoration(
                  color: colors.error,
                  borderRadius: const BorderRadius.horizontal(
                    left: Radius.circular(12),
                  ),
                ),
                alignment: Alignment.center,
                child: Icon(Icons.delete_outline, color: colors.onError),
              ),
            ),
          ),
          Transform.translate(
            offset: Offset(_offset, 0),
            child: GestureDetector(
              onHorizontalDragStart: (_) => setState(() => _dragging = true),
              onHorizontalDragUpdate: (details) {
                setState(() {
                  _offset = (_offset + details.delta.dx).clamp(0, _maxSwipe);
                });
              },
              onHorizontalDragEnd: (_) => _finishSwipe(),
              onHorizontalDragCancel: _finishSwipe,
              child: AnimatedContainer(
                duration: _dragging
                    ? Duration.zero
                    : const Duration(milliseconds: 180),
                curve: Curves.easeOut,
                child: Card(
                  margin: EdgeInsets.zero,
                  child: ListTile(
                    onTap: widget.onOpen,
                    title: Text(widget.exercise.exerciseName),
                    subtitle: Text(
                      '${widget.exercise.muscle} · $completed/${widget.exercise.sets.length} sets',
                    ),
                    trailing: IconButton(
                      tooltip: 'Change exercise',
                      onPressed: widget.onReplace,
                      icon: const Icon(Icons.swap_horiz),
                    ),
                  ),
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}
