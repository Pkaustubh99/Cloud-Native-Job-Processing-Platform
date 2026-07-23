import 'package:flutter/material.dart';
import 'package:kiosk_core/kiosk_core.dart';
import 'package:kiosk_data/kiosk_data.dart';

/// Shows the patient's own MindCheck entries — the EMA check-ins, journals and
/// game sessions that feed the prediction. Without this the dashboard surfaces
/// a probability with nothing a clinician can inspect behind it.
class MindCheckPanel extends StatefulWidget {
  const MindCheckPanel({super.key, required this.participant});

  final Participant participant;

  @override
  State<MindCheckPanel> createState() => _MindCheckPanelState();
}

class _MindCheckPanelState extends State<MindCheckPanel> {
  late Future<List<MindCheckDay>> _future;

  @override
  void initState() {
    super.initState();
    _future = MindCheckRepository().fetchForParticipant(widget.participant.id);
  }

  @override
  void didUpdateWidget(MindCheckPanel old) {
    super.didUpdateWidget(old);
    if (old.participant.id != widget.participant.id) _reload();
  }

  void _reload() {
    setState(() {
      _future =
          MindCheckRepository().fetchForParticipant(widget.participant.id);
    });
  }

  @override
  Widget build(BuildContext context) {
    return FutureBuilder<List<MindCheckDay>>(
      future: _future,
      builder: (context, snap) {
        if (snap.connectionState == ConnectionState.waiting) {
          return const Center(child: CircularProgressIndicator());
        }

        if (snap.hasError) {
          return _Message(
            icon: Icons.error_outline,
            title: 'Could not load MindCheck data',
            detail: '${snap.error}',
            onRetry: _reload,
          );
        }

        final days = snap.data ?? const [];
        if (days.isEmpty) {
          return _Message(
            icon: Icons.phone_iphone,
            title: 'No MindCheck activity yet',
            detail: 'This patient has not recorded any check-ins, journals or '
                'games. They sign in to MindCheck with their phone number.',
            onRetry: _reload,
          );
        }

        return Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Padding(
              padding: const EdgeInsets.fromLTRB(16, 12, 16, 0),
              child: Row(
                children: [
                  Expanded(
                    child: Text(
                      '${days.length} day${days.length == 1 ? '' : 's'} of activity',
                      style: Theme.of(context).textTheme.titleSmall,
                    ),
                  ),
                  IconButton(
                    onPressed: _reload,
                    tooltip: 'Refresh',
                    icon: const Icon(Icons.refresh),
                  ),
                ],
              ),
            ),
            Expanded(
              child: ListView.builder(
                padding: const EdgeInsets.all(16),
                itemCount: days.length,
                itemBuilder: (context, i) => _DayCard(day: days[i]),
              ),
            ),
          ],
        );
      },
    );
  }
}

class _DayCard extends StatefulWidget {
  const _DayCard({required this.day});

  final MindCheckDay day;

  @override
  State<_DayCard> createState() => _DayCardState();
}

class _DayCardState extends State<_DayCard> {
  /// Which questionnaires/EMA check-ins are expanded to show each item. Item
  /// lists can be long (PHQ-9 alone is 10 questions), so they start collapsed.
  final _expandedQuestionnaires = <String>{};
  final _expandedEma = <int>{};

  @override
  Widget build(BuildContext context) {
    final day = widget.day;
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
                Text(day.date, style: theme.textTheme.titleMedium),
                const Spacer(),
                if (day.emaEntries > 0)
                  Text(
                    '${day.emaEntries} check-in${day.emaEntries == 1 ? '' : 's'}',
                    style: theme.textTheme.bodySmall,
                  ),
              ],
            ),
            if (day.questionnaires.isNotEmpty) ...[
              const SizedBox(height: 12),
              Wrap(
                spacing: 8,
                runSpacing: 8,
                children: [
                  for (final q in day.questionnaires.entries)
                    _ExpandableChip(
                      label: '${q.key}  ${_fmt(q.value)}',
                      backgroundColor: theme.colorScheme.primaryContainer,
                      expandable: day.questionnaireItems[q.key] != null,
                      expanded: _expandedQuestionnaires.contains(q.key),
                      onTap: () => setState(() {
                        if (!_expandedQuestionnaires.remove(q.key)) {
                          _expandedQuestionnaires.add(q.key);
                        }
                      }),
                    ),
                ],
              ),
              for (final q in day.questionnaires.entries)
                if (_expandedQuestionnaires.contains(q.key) &&
                    day.questionnaireItems[q.key] != null)
                  _QAList(
                    title: q.key,
                    items: day.questionnaireItems[q.key]!,
                  ),
            ],
            if (day.ema.isNotEmpty) ...[
              const SizedBox(height: 12),
              Wrap(
                spacing: 8,
                runSpacing: 8,
                children: [
                  for (final e in day.ema.entries)
                    Chip(
                      visualDensity: VisualDensity.compact,
                      label: Text('${_pretty(e.key)}  ${_fmt(e.value)}'),
                    ),
                ],
              ),
              if (day.emaResponses.isNotEmpty)
                for (var i = 0; i < day.emaResponses.length; i++)
                  Padding(
                    padding: const EdgeInsets.only(top: 4),
                    child: _ExpandableChip(
                      label: 'Check-in ${i + 1} answers',
                      expandable: true,
                      expanded: _expandedEma.contains(i),
                      onTap: () => setState(() {
                        if (!_expandedEma.remove(i)) _expandedEma.add(i);
                      }),
                    ),
                  ),
              for (var i = 0; i < day.emaResponses.length; i++)
                if (_expandedEma.contains(i))
                  _QAList(
                    title: 'Check-in ${i + 1}',
                    items: day.emaResponses[i],
                  ),
            ],
            for (final j in day.journals) ...[
              const SizedBox(height: 12),
              Container(
                width: double.infinity,
                padding: const EdgeInsets.all(12),
                decoration: BoxDecoration(
                  color: theme.colorScheme.surfaceContainerHighest
                      .withValues(alpha: 0.5),
                  borderRadius: BorderRadius.circular(8),
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    SelectableText(j.text, style: theme.textTheme.bodyMedium),
                    if (j.emotions.isNotEmpty) ...[
                      const SizedBox(height: 8),
                      Text(
                        j.emotions.join(' · '),
                        style: theme.textTheme.bodySmall,
                      ),
                    ],
                  ],
                ),
              ),
            ],
            if (day.games.isNotEmpty) ...[
              const SizedBox(height: 12),
              for (final g in day.games)
                Padding(
                  padding: const EdgeInsets.only(bottom: 4),
                  child: Text(
                    '${_pretty(g.type)}: '
                    '${g.metrics.entries.map((m) => '${_pretty(m.key)} ${_fmt(m.value)}').join('  ·  ')}',
                    style: theme.textTheme.bodySmall,
                  ),
                ),
            ],
          ],
        ),
      ),
    );
  }

  static String _fmt(num v) {
    if (v is int || v == v.roundToDouble()) return v.round().toString();
    return v.toStringAsFixed(1);
  }

  /// "averageReactionTime" -> "average reaction time"
  static String _pretty(String key) {
    final spaced = key
        .replaceAll('_', ' ')
        .replaceAllMapped(RegExp(r'([a-z])([A-Z])'),
            (m) => '${m[1]} ${m[2]!.toLowerCase()}');
    return spaced.isEmpty
        ? key
        : '${spaced[0].toUpperCase()}${spaced.substring(1)}';
  }
}

/// A chip that expands an item list on tap, with a chevron when it can.
class _ExpandableChip extends StatelessWidget {
  const _ExpandableChip({
    required this.label,
    this.backgroundColor,
    required this.expandable,
    required this.expanded,
    required this.onTap,
  });

  final String label;
  final Color? backgroundColor;
  final bool expandable;
  final bool expanded;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return ActionChip(
      visualDensity: VisualDensity.compact,
      backgroundColor: backgroundColor,
      onPressed: expandable ? onTap : null,
      label: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Text(label),
          if (expandable) ...[
            const SizedBox(width: 4),
            Icon(expanded ? Icons.expand_less : Icons.expand_more, size: 16),
          ],
        ],
      ),
    );
  }
}

/// The question/answer pairs behind one questionnaire or check-in.
class _QAList extends StatelessWidget {
  const _QAList({required this.title, required this.items});

  final String title;
  final List<MindCheckQAItem> items;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Container(
      width: double.infinity,
      margin: const EdgeInsets.only(top: 8),
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: theme.colorScheme.surfaceContainerHighest.withValues(alpha: 0.35),
        borderRadius: BorderRadius.circular(8),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          for (final item in items)
            Padding(
              padding: const EdgeInsets.symmetric(vertical: 4),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(item.question, style: theme.textTheme.bodySmall),
                  Text(
                    item.answer,
                    style: theme.textTheme.bodyMedium
                        ?.copyWith(fontWeight: FontWeight.w600),
                  ),
                ],
              ),
            ),
        ],
      ),
    );
  }
}

class _Message extends StatelessWidget {
  const _Message({
    required this.icon,
    required this.title,
    required this.detail,
    required this.onRetry,
  });

  final IconData icon;
  final String title;
  final String detail;
  final VoidCallback onRetry;

  @override
  Widget build(BuildContext context) {
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(32),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(icon, size: 40),
            const SizedBox(height: 12),
            Text(title, style: Theme.of(context).textTheme.titleMedium),
            const SizedBox(height: 8),
            Text(detail, textAlign: TextAlign.center),
            const SizedBox(height: 16),
            TextButton.icon(
              onPressed: onRetry,
              icon: const Icon(Icons.refresh),
              label: const Text('Retry'),
            ),
          ],
        ),
      ),
    );
  }
}
