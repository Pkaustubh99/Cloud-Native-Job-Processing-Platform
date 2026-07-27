import 'package:flutter/material.dart';
import 'package:kiosk_data/kiosk_data.dart';

/// "Was this report useful?" prompt shown after a report/prediction. The
/// physician answers Yes/No once per visit and can optionally add a typed
/// comment. Responses are stored and rolled up in the admin dashboard to
/// measure whether the reports are actually helping.
class ReportFeedbackBar extends StatefulWidget {
  const ReportFeedbackBar({
    super.key,
    required this.clientId,
    required this.physicianId,
    required this.participantId,
    this.repository,
  });

  final String clientId;
  final String physicianId;
  final String participantId;

  /// Injectable for tests.
  final ReportFeedbackRepository? repository;

  @override
  State<ReportFeedbackBar> createState() => _ReportFeedbackBarState();
}

class _ReportFeedbackBarState extends State<ReportFeedbackBar> {
  late final ReportFeedbackRepository _repo =
      widget.repository ?? ReportFeedbackRepository();
  final _note = TextEditingController();
  bool _submitting = false;
  bool? _submitted; // null = not answered, else the value sent

  @override
  void dispose() {
    _note.dispose();
    super.dispose();
  }

  // A fresh prompt whenever the selected patient changes — one answer per visit.
  @override
  void didUpdateWidget(ReportFeedbackBar old) {
    super.didUpdateWidget(old);
    if (old.participantId != widget.participantId) {
      _note.clear();
      setState(() {
        _submitted = null;
        _submitting = false;
      });
    }
  }

  Future<void> _send(bool useful) async {
    setState(() => _submitting = true);
    try {
      await _repo.submit(
        clientId: widget.clientId,
        physicianId: widget.physicianId,
        participantId: widget.participantId,
        useful: useful,
        note: _note.text,
      );
      if (mounted) setState(() => _submitted = useful);
    } catch (e) {
      if (mounted) {
        setState(() => _submitting = false);
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Could not save feedback: $e')),
        );
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Card(
      margin: const EdgeInsets.all(16),
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: _submitted != null ? _thanks(theme) : _prompt(theme),
      ),
    );
  }

  Widget _thanks(ThemeData theme) {
    return Row(
      children: [
        Icon(Icons.check_circle, color: theme.colorScheme.primary),
        const SizedBox(width: 12),
        Expanded(
          child: Text(
            _submitted!
                ? 'Thanks — recorded as useful.'
                : 'Thanks — recorded as not useful.',
            style: theme.textTheme.bodyMedium,
          ),
        ),
        TextButton(
          onPressed:
              _submitting ? null : () => setState(() => _submitted = null),
          child: const Text('Change'),
        ),
      ],
    );
  }

  Widget _prompt(ThemeData theme) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          'Was this report useful for this visit?',
          style: theme.textTheme.titleSmall,
        ),
        const SizedBox(height: 12),
        TextField(
          controller: _note,
          enabled: !_submitting,
          minLines: 1,
          maxLines: 4,
          decoration: const InputDecoration(
            labelText: 'Comments (optional)',
            hintText: 'Anything that would make the report more useful?',
            border: OutlineInputBorder(),
            isDense: true,
          ),
        ),
        const SizedBox(height: 12),
        Row(
          children: [
            Expanded(
              child: OutlinedButton.icon(
                onPressed: _submitting ? null : () => _send(true),
                icon: const Icon(Icons.thumb_up_outlined),
                label: const Text('Yes'),
              ),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: OutlinedButton.icon(
                onPressed: _submitting ? null : () => _send(false),
                icon: const Icon(Icons.thumb_down_outlined),
                label: const Text('No'),
              ),
            ),
          ],
        ),
        if (_submitting) ...[
          const SizedBox(height: 12),
          const LinearProgressIndicator(),
        ],
      ],
    );
  }
}
