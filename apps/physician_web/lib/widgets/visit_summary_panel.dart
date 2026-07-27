import 'package:flutter/material.dart';
import 'package:kiosk_core/kiosk_core.dart';
import 'package:kiosk_data/kiosk_data.dart';

import 'patient_dashboard.dart';

/// The "Summary" tab: lets the therapist mark a physical visit (which generates
/// an emotionally-evaluated summary of the patient's MindCheck activity since
/// their last visit) and shows past visit summaries.
class VisitSummaryPanel extends StatefulWidget {
  const VisitSummaryPanel({
    super.key,
    required this.participant,
    required this.physicianId,
  });

  final Participant participant;
  final String physicianId;

  @override
  State<VisitSummaryPanel> createState() => _VisitSummaryPanelState();
}

class _VisitSummaryPanelState extends State<VisitSummaryPanel> {
  final _repo = VisitRepository();
  final _mindcheck = MindCheckRepository();
  late Future<PatientDashboardData> _dashboard;
  bool _marking = false;

  @override
  void initState() {
    super.initState();
    _dashboard = _loadDashboard();
  }

  @override
  void didUpdateWidget(VisitSummaryPanel old) {
    super.didUpdateWidget(old);
    if (old.participant.id != widget.participant.id) {
      setState(() => _dashboard = _loadDashboard());
    }
  }

  Future<PatientDashboardData> _loadDashboard() async {
    final days = await _mindcheck.fetchForParticipant(widget.participant.id);
    return PatientDashboardData.fromDays(days);
  }

  Future<void> _markVisit() async {
    final noteController = TextEditingController();
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('Mark visit'),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Text(
              'This records a clinic visit for this patient and generates a '
              'summary of their MindCheck activity since the last visit.',
            ),
            const SizedBox(height: 16),
            TextField(
              controller: noteController,
              minLines: 1,
              maxLines: 3,
              decoration: const InputDecoration(
                labelText: 'Visit note (optional)',
                border: OutlineInputBorder(),
              ),
            ),
          ],
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx, false),
            child: const Text('Cancel'),
          ),
          FilledButton(
            onPressed: () => Navigator.pop(ctx, true),
            child: const Text('Mark visit'),
          ),
        ],
      ),
    );
    if (confirmed != true || !mounted) return;

    setState(() => _marking = true);
    try {
      await _repo.markVisit(
        participant: widget.participant,
        physicianId: widget.physicianId,
        note: noteController.text,
      );
      if (mounted) setState(() => _dashboard = _loadDashboard());
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Could not mark visit: $e')),
        );
      }
    } finally {
      if (mounted) setState(() => _marking = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    return SingleChildScrollView(
      padding: const EdgeInsets.all(12),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          // Graphical dashboard (charts + stats), styled like the report card.
          FutureBuilder<PatientDashboardData>(
            future: _dashboard,
            builder: (context, snap) {
              if (!snap.hasData) {
                return const Padding(
                  padding: EdgeInsets.all(24),
                  child: Center(child: CircularProgressIndicator()),
                );
              }
              return PatientDashboard(data: snap.data!);
            },
          ),
          const SizedBox(height: 8),
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 6),
            child: FilledButton.icon(
              onPressed: _marking ? null : _markVisit,
              icon: _marking
                  ? const SizedBox(
                      width: 18,
                      height: 18,
                      child: CircularProgressIndicator(strokeWidth: 2),
                    )
                  : const Icon(Icons.event_available),
              label: Text(_marking ? 'Generating summary…' : 'Mark visit'),
            ),
          ),
          const SizedBox(height: 12),
          StreamBuilder<List<Visit>>(
            stream: _repo.watchForParticipant(
              widget.participant.id,
              widget.participant.clientId,
            ),
            builder: (context, snap) {
              if (snap.hasError) {
                return Padding(
                  padding: const EdgeInsets.all(24),
                  child: Text('Could not load visits: ${snap.error}',
                      textAlign: TextAlign.center),
                );
              }
              if (!snap.hasData) {
                return const Padding(
                  padding: EdgeInsets.all(24),
                  child: Center(child: CircularProgressIndicator()),
                );
              }
              final visits = snap.data!;
              if (visits.isEmpty) {
                return const Padding(
                  padding: EdgeInsets.all(24),
                  child: Text(
                    'No visits marked yet. Tap "Mark visit" at the end of a '
                    'clinic visit to record it and save a narrative summary.',
                    textAlign: TextAlign.center,
                  ),
                );
              }
              return Column(
                children: [
                  for (var i = 0; i < visits.length; i++)
                    _VisitCard(visit: visits[i], isLatest: i == 0),
                ],
              );
            },
          ),
        ],
      ),
    );
  }
}

class _VisitCard extends StatelessWidget {
  const _VisitCard({required this.visit, required this.isLatest});

  final Visit visit;
  final bool isLatest;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Card(
      margin: const EdgeInsets.only(bottom: 12),
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Text(
                  _fmtDate(visit.visitDate ?? visit.createdAt),
                  style: theme.textTheme.titleMedium,
                ),
                const SizedBox(width: 8),
                if (isLatest)
                  Chip(
                    label: const Text('Latest'),
                    visualDensity: VisualDensity.compact,
                    backgroundColor: theme.colorScheme.primaryContainer,
                  ),
              ],
            ),
            const SizedBox(height: 8),
            Wrap(
              spacing: 8,
              runSpacing: 8,
              children: [
                _stat('${visit.journalCount}', 'journals'),
                _stat('${visit.emaCount}', 'check-ins'),
                _stat('${visit.questionnaireCount}', 'questionnaires'),
                if (visit.emotionalTone.isNotEmpty)
                  Chip(
                    visualDensity: VisualDensity.compact,
                    label: Text(
                      visit.emotionalTone +
                          (visit.positivePercent != null
                              ? ' · ${visit.positivePercent}% +'
                              : ''),
                    ),
                  ),
                if (visit.moodAvg != null)
                  Chip(
                    visualDensity: VisualDensity.compact,
                    label: Text('mood ${visit.moodAvg!.toStringAsFixed(1)}/10'),
                  ),
              ],
            ),
            const SizedBox(height: 12),
            Container(
              width: double.infinity,
              padding: const EdgeInsets.all(12),
              decoration: BoxDecoration(
                color: theme.colorScheme.surfaceContainerHighest
                    .withValues(alpha: 0.5),
                borderRadius: BorderRadius.circular(8),
              ),
              child: SelectableText(
                visit.summaryText,
                style: theme.textTheme.bodyMedium,
              ),
            ),
            if (visit.note.isNotEmpty) ...[
              const SizedBox(height: 8),
              Text('Note: ${visit.note}', style: theme.textTheme.bodySmall),
            ],
          ],
        ),
      ),
    );
  }

  Widget _stat(String value, String label) => Chip(
        visualDensity: VisualDensity.compact,
        label: Text('$value $label'),
      );

  static String _fmtDate(DateTime? d) {
    if (d == null) return 'Visit';
    return '${d.year}-${d.month.toString().padLeft(2, '0')}-'
        '${d.day.toString().padLeft(2, '0')}';
  }
}
