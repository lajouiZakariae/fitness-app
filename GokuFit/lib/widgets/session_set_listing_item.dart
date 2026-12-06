import 'package:material_ui/material_ui.dart';

import '../models/session.dart';

class SessionSetListingItem extends StatefulWidget {
  const SessionSetListingItem({
    required this.set,
    required this.editable,
    required this.repsController,
    required this.weightController,
    required this.onRepsSave,
    required this.onWeightSave,
    required this.onToggle,
    super.key,
  });

  final SessionSet set;
  final bool editable;
  final TextEditingController repsController;
  final TextEditingController weightController;
  final VoidCallback onRepsSave;
  final VoidCallback onWeightSave;
  final ValueChanged<bool> onToggle;

  @override
  State<SessionSetListingItem> createState() => _SessionSetListingItemState();
}

class _SessionSetListingItemState extends State<SessionSetListingItem> {
  late final FocusNode _repsFocus;
  late final FocusNode _weightFocus;

  @override
  void initState() {
    super.initState();
    _repsFocus = FocusNode()..addListener(_onRepsFocusChanged);
    _weightFocus = FocusNode()..addListener(_onWeightFocusChanged);
  }

  void _onRepsFocusChanged() {
    if (!_repsFocus.hasFocus) widget.onRepsSave();
  }

  void _onWeightFocusChanged() {
    if (!_weightFocus.hasFocus) widget.onWeightSave();
  }

  @override
  void dispose() {
    _repsFocus
      ..removeListener(_onRepsFocusChanged)
      ..dispose();
    _weightFocus
      ..removeListener(_onWeightFocusChanged)
      ..dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final set = widget.set;
    return Row(
      children: [
        Expanded(flex: 1, child: Text('${set.setNumber}')),
        Expanded(
          flex: 2,
          child: TextField(
            controller: widget.repsController,
            focusNode: _repsFocus,
            enabled: widget.editable,
            keyboardType: TextInputType.number,
            textAlign: TextAlign.center,
            decoration: const InputDecoration(labelText: 'Reps'),
            onEditingComplete: _repsFocus.unfocus,
          ),
        ),
        const SizedBox(width: 8),
        Expanded(
          flex: 3,
          child: TextField(
            controller: widget.weightController,
            focusNode: _weightFocus,
            enabled: widget.editable,
            keyboardType: const TextInputType.numberWithOptions(decimal: true),
            textAlign: TextAlign.center,
            decoration: const InputDecoration(labelText: 'Weight kg'),
            onEditingComplete: _weightFocus.unfocus,
          ),
        ),
        Checkbox(
          value: set.completed,
          onChanged: widget.editable
              ? (value) => widget.onToggle(value ?? false)
              : null,
        ),
      ],
    );
  }
}
