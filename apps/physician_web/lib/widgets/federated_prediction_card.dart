import 'package:flutter/material.dart';
import 'package:kiosk_core/kiosk_core.dart';
import 'package:kiosk_data/kiosk_data.dart';

/// Doctor-facing card that shows the ML response prediction for a participant.
///
/// It runs the model ON THE DEVICE via [FederatedPredictionService]:
///   fetch global weights -> build features from questionnaire + MindCheck data
///   -> predict -> show probability + confidence.
///
/// Raw patient data never leaves the device; only weights sync with the server.
///
/// NOTE for Kaustubh: the questionnaire totals (PHQ-9 / GAD-7 / MMSE) should come
/// from THIS participant's latest session results. They're passed in below —
/// wire them from your SessionRepository results. Everything else works as-is.
class FederatedPredictionCard extends StatefulWidget {
  const FederatedPredictionCard({
    super.key,
    required this.participant,
    required this.serverBaseUrl,
    this.phq9Total = 0,
    this.gad7Total = 0,
    this.mmseTotal = 0,
    this.traumaFlag = 0,
    this.handednessCode = 1, // 1 = right-handed (default)
  });

  final Participant participant;

  /// Federated server base URL, e.g. `http://your-server:8000` (no trailing slash).
  final String serverBaseUrl;

  // Wire these from the latest session's results:
  final int phq9Total;
  final int gad7Total;
  final int mmseTotal;
  final int traumaFlag;
  final int handednessCode;

  @override
  State<FederatedPredictionCard> createState() =>
      _FederatedPredictionCardState();
}

class _FederatedPredictionCardState extends State<FederatedPredictionCard> {
  Future<DashboardPrediction>? _future;

  int get _daysSinceV1 {
    final start = widget.participant.registeredAt ??
        widget.participant.createdAt ??
        DateTime.now();
    final d = DateTime.now().difference(start).inDays;
    if (d < 0) return 0;
    if (d > 3650) return 3650;
    return d;
  }

  QuestionnaireFeatures _questionnaire() {
    final g = widget.participant.gender.trim().toUpperCase();
    return QuestionnaireFeatures(
      ageYears: (widget.participant.age ?? 0).toDouble(),
      genderCode: (g == 'M' || g == 'MALE') ? 1 : 0,
      handednessCode: widget.handednessCode.toDouble(),
      traumaFlag: widget.traumaFlag.toDouble(),
      phq9Total: widget.phq9Total.toDouble(),
      gad7Total: widget.gad7Total.toDouble(),
      mmseTotal: widget.mmseTotal.toDouble(),
    );
  }

  void _run() {
    final service = FederatedPredictionService(
      client: FederatedClient(baseUrl: widget.serverBaseUrl),
      featureBuilder: MindcheckFeatureBuilder(),
    );
    setState(() {
      _future = service.predictForParticipant(
        participantId: widget.participant.id,
        questionnaire: _questionnaire(),
        daysSinceV1: _daysSinceV1,
      );
    });
  }

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.all(16),
      child: Card(
        child: Padding(
          padding: const EdgeInsets.all(20),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            mainAxisSize: MainAxisSize.min,
            children: [
              Row(
                children: [
                  const Icon(Icons.insights),
                  const SizedBox(width: 8),
                  Text('Response prediction',
                      style: Theme.of(context).textTheme.titleMedium),
                  const Spacer(),
                  FilledButton.icon(
                    onPressed: _run,
                    icon: const Icon(Icons.play_arrow),
                    label: Text(_future == null ? 'Generate' : 'Refresh'),
                  ),
                ],
              ),
              const SizedBox(height: 16),
              if (_future == null)
                const Text(
                  'Tap Generate to compute the response prediction from the '
                  'questionnaire + this patient\'s MindCheck data.',
                )
              else
                FutureBuilder<DashboardPrediction>(
                  future: _future,
                  builder: (context, snap) {
                    if (snap.connectionState == ConnectionState.waiting) {
                      return const Padding(
                        padding: EdgeInsets.all(24),
                        child: Center(child: CircularProgressIndicator()),
                      );
                    }
                    if (snap.hasError) {
                      return Text('Could not compute prediction: ${snap.error}',
                          style: const TextStyle(color: Colors.red));
                    }
                    final r = snap.data!;
                    return _result(context, r);
                  },
                ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _result(BuildContext context, DashboardPrediction r) {
    final label = r.probabilityOfResponse >= 0.5 ? 'Responder' : 'Non-responder';
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text('${r.percent}%',
            style: Theme.of(context)
                .textTheme
                .displaySmall
                ?.copyWith(fontWeight: FontWeight.w600)),
        Text('probability of response'),
        const SizedBox(height: 12),
        Wrap(
          spacing: 8,
          children: [
            Chip(label: Text(label)),
            Chip(label: Text('Confidence: ${r.confidenceLevel}')),
            Chip(label: Text('Layer: ${r.layerUsed}')),
            Chip(label: Text('Model v${r.modelVersion}')),
          ],
        ),
        const SizedBox(height: 12),
        Text(
          'Research use only — guidance, not a diagnosis. Small-sample prototype.',
          style: Theme.of(context).textTheme.bodySmall,
        ),
      ],
    );
  }
}
