import 'package:flutter/material.dart';
import 'package:kiosk_core/kiosk_core.dart';
import 'package:kiosk_data/kiosk_data.dart';

import 'viz_by_date_view.dart';
import 'viz_trends_view.dart';

enum _VizRail { byDate, trends }

/// Physician Visualisations: By date + Trends over kiosk session results.
class VisualisationsPanel extends StatefulWidget {
  const VisualisationsPanel({
    super.key,
    required this.participant,
    required this.clientId,
    required this.physicianId,
    this.onOpenSessionExport,
  });

  final Participant participant;
  final String clientId;
  final String physicianId;

  /// Optional hook to open session PDF picker (Sessions tab is hidden).
  final VoidCallback? onOpenSessionExport;

  @override
  State<VisualisationsPanel> createState() => _VisualisationsPanelState();
}

class _VisualisationsPanelState extends State<VisualisationsPanel> {
  _VizRail _rail = _VizRail.byDate;
  Future<VizDataset>? _future;

  @override
  void initState() {
    super.initState();
    _reload();
  }

  @override
  void didUpdateWidget(covariant VisualisationsPanel oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.participant.id != widget.participant.id) {
      _reload();
    }
  }

  void _reload() {
    setState(() {
      _future = VizDataLoader.load(
        sessions: SessionRepository(),
        clientId: widget.clientId,
        participantId: widget.participant.id,
        physicianId: widget.physicianId,
      );
    });
  }

  @override
  Widget build(BuildContext context) {
    return Row(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        SizedBox(
          width: 200,
          child: ListView(
            children: [
              ListTile(
                dense: true,
                selected: _rail == _VizRail.byDate,
                title: const Text('By date'),
                onTap: () => setState(() => _rail = _VizRail.byDate),
              ),
              ListTile(
                dense: true,
                selected: _rail == _VizRail.trends,
                title: const Text('Trends'),
                onTap: () => setState(() => _rail = _VizRail.trends),
              ),
              if (widget.onOpenSessionExport != null) ...[
                const Divider(),
                ListTile(
                  dense: true,
                  leading: const Icon(Icons.picture_as_pdf_outlined, size: 20),
                  title: const Text('Export PDF'),
                  subtitle: const Text('Session results'),
                  onTap: widget.onOpenSessionExport,
                ),
              ],
            ],
          ),
        ),
        const VerticalDivider(width: 1),
        Expanded(
          child: FutureBuilder<VizDataset>(
            future: _future,
            builder: (context, snap) {
              if (snap.hasError) {
                return Center(
                  child: Text('Could not load results: ${snap.error}'),
                );
              }
              if (!snap.hasData) {
                return const Center(child: CircularProgressIndicator());
              }
              final data = snap.data!;
              if (data.isEmpty) {
                return const Center(
                  child: Text('No kiosk session results yet.'),
                );
              }
              return switch (_rail) {
                _VizRail.byDate => VizByDateView(dataset: data),
                _VizRail.trends => VizTrendsView(dataset: data),
              };
            },
          ),
        ),
      ],
    );
  }
}

const _months = [
  'Jan',
  'Feb',
  'Mar',
  'Apr',
  'May',
  'Jun',
  'Jul',
  'Aug',
  'Sep',
  'Oct',
  'Nov',
  'Dec',
];

String vizFormatDate(DateTime at) {
  final d = at.toLocal();
  return '${_months[d.month - 1]} ${d.day}, ${d.year}';
}
