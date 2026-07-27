import 'package:flutter/material.dart';
import 'package:kiosk_core/kiosk_core.dart';
import 'package:kiosk_data/kiosk_data.dart';

/// Admin view of a clinic's report feedback: the useful/not-useful tally plus
/// each individual response.
class ClientFeedbackScreen extends StatelessWidget {
  const ClientFeedbackScreen({super.key, required this.client});

  final Client client;

  @override
  Widget build(BuildContext context) {
    final repo = ReportFeedbackRepository();
    return Scaffold(
      appBar: AppBar(title: Text('${client.name} — report feedback')),
      body: StreamBuilder<List<ReportFeedback>>(
        stream: repo.watchForClient(client.id),
        builder: (context, snap) {
          if (!snap.hasData) {
            return const Center(child: CircularProgressIndicator());
          }
          final list = snap.data!;
          final useful = list.where((f) => f.useful).length;
          final notUseful = list.length - useful;
          final pct = list.isEmpty
              ? null
              : ((useful / list.length) * 100).round();

          return Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              _SummaryCard(
                useful: useful,
                notUseful: notUseful,
                usefulPercent: pct,
              ),
              const Divider(height: 1),
              Expanded(
                child: list.isEmpty
                    ? const Center(
                        child: Padding(
                          padding: EdgeInsets.all(32),
                          child: Text(
                            'No feedback yet. Physicians are asked after each '
                            'visit whether the report was useful.',
                            textAlign: TextAlign.center,
                          ),
                        ),
                      )
                    : ListView.separated(
                        itemCount: list.length,
                        separatorBuilder: (_, __) => const Divider(height: 1),
                        itemBuilder: (context, i) {
                          final f = list[i];
                          return ListTile(
                            leading: Icon(
                              f.useful
                                  ? Icons.thumb_up
                                  : Icons.thumb_down,
                              color: f.useful ? Colors.green : Colors.redAccent,
                            ),
                            title: Text(f.useful ? 'Useful' : 'Not useful'),
                            subtitle: Text(
                              'Patient ${f.participantId}'
                              '${f.note.isNotEmpty ? '\n${f.note}' : ''}',
                            ),
                            trailing: Text(_fmtDate(f.createdAt)),
                          );
                        },
                      ),
              ),
            ],
          );
        },
      ),
    );
  }

  static String _fmtDate(DateTime? d) {
    if (d == null) return '';
    return '${d.year}-${d.month.toString().padLeft(2, '0')}-'
        '${d.day.toString().padLeft(2, '0')}';
  }
}

class _SummaryCard extends StatelessWidget {
  const _SummaryCard({
    required this.useful,
    required this.notUseful,
    required this.usefulPercent,
  });

  final int useful;
  final int notUseful;
  final int? usefulPercent;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Padding(
      padding: const EdgeInsets.all(16),
      child: Row(
        children: [
          _Stat(label: 'Useful', value: '$useful', color: Colors.green),
          const SizedBox(width: 24),
          _Stat(
            label: 'Not useful',
            value: '$notUseful',
            color: Colors.redAccent,
          ),
          const Spacer(),
          if (usefulPercent != null)
            Column(
              crossAxisAlignment: CrossAxisAlignment.end,
              children: [
                Text('$usefulPercent%',
                    style: theme.textTheme.headlineMedium),
                Text('found useful', style: theme.textTheme.bodySmall),
              ],
            ),
        ],
      ),
    );
  }
}

class _Stat extends StatelessWidget {
  const _Stat({required this.label, required this.value, required this.color});

  final String label;
  final String value;
  final Color color;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(value,
            style: theme.textTheme.headlineSmall?.copyWith(color: color)),
        Text(label, style: theme.textTheme.bodySmall),
      ],
    );
  }
}
