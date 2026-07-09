import 'package:flutter/material.dart';
import 'package:kiosk_data/kiosk_data.dart';

class SessionNoteEditor extends StatefulWidget {
  const SessionNoteEditor({
    super.key,
    required this.sessionId,
    required this.initialNote,
    required this.onSaved,
  });

  final String sessionId;
  final String initialNote;
  final void Function(String note) onSaved;

  @override
  State<SessionNoteEditor> createState() => _SessionNoteEditorState();
}

class _SessionNoteEditorState extends State<SessionNoteEditor> {
  late final TextEditingController _controller;
  var _saving = false;
  var _dirty = false;

  @override
  void initState() {
    super.initState();
    _controller = TextEditingController(text: widget.initialNote);
    _controller.addListener(() => _dirty = true);
  }

  @override
  void didUpdateWidget(SessionNoteEditor oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.sessionId != widget.sessionId) {
      _controller.text = widget.initialNote;
      _dirty = false;
    }
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  Future<void> _save() async {
    setState(() => _saving = true);
    try {
      await SessionRepository().updateSessionNote(
        sessionId: widget.sessionId,
        note: _controller.text,
      );
      widget.onSaved(_controller.text);
      _dirty = false;
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Session note saved')),
        );
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('$e')),
        );
      }
    } finally {
      if (mounted) setState(() => _saving = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Text(
          'Session note',
          style: Theme.of(context).textTheme.titleSmall,
        ),
        const SizedBox(height: 8),
        TextField(
          controller: _controller,
          decoration: const InputDecoration(
            hintText: 'Clinician notes for this session…',
            border: OutlineInputBorder(),
          ),
          maxLines: 4,
          enabled: !_saving,
        ),
        const SizedBox(height: 8),
        Align(
          alignment: Alignment.centerRight,
          child: FilledButton(
            onPressed: _saving || !_dirty ? null : _save,
            child: _saving
                ? const SizedBox(
                    width: 20,
                    height: 20,
                    child: CircularProgressIndicator(strokeWidth: 2),
                  )
                : const Text('Save note'),
          ),
        ),
      ],
    );
  }
}
