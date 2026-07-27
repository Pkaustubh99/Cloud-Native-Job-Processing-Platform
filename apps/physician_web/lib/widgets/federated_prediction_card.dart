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
/// The questionnaire totals (PHQ-9 / GAD-7) are read from THIS participant's
/// latest kiosk session results at prediction time. Explicit values can still be
/// passed to override that (e.g. for tests). MMSE is not collected at the kiosk,
/// so it stays unmeasured unless supplied.
class FederatedPredictionCard extends StatefulWidget {
  const FederatedPredictionCard({
    super.key,
    required this.participant,
    required this.clientId,
    required this.serverBaseUrl,
    this.phq9Total,
    this.gad7Total,
    this.mmseTotal,
    this.traumaFlag,
    this.handednessCode,
  });

  final Participant participant;
  final String clientId;

  /// Federated server base URL, e.g. `http://your-server:8000` (no trailing slash).
  final String serverBaseUrl;

  /// Optional overrides. **null means not measured** — never pass 0 as a
  /// stand-in. A missing score becomes the population mean; a zero asserts the
  /// patient actually scored zero, which saturates the model. When null, PHQ-9
  /// and GAD-7 are loaded from the latest session.
  final int? phq9Total;
  final int? gad7Total;
  final int? mmseTotal;
  final int? traumaFlag;
  final int? handednessCode;

  @override
  State<FederatedPredictionCard> createState() =>
      _FederatedPredictionCardState();
}

class _FederatedPredictionCardState extends State<FederatedPredictionCard> {
  Future<DashboardPrediction>? _future;

  // Effective scores used for the last run (from the latest session, or the
  // override). Drive the "not measured" banner off these.
  int? _phq9;
  int? _gad7;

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
    final knownGender = g == 'M' || g == 'MALE' || g == 'F' || g == 'FEMALE';
    return QuestionnaireFeatures(
      ageYears: widget.participant.age?.toDouble(),
      genderCode: knownGender ? ((g == 'M' || g == 'MALE') ? 1 : 0) : null,
      handednessCode: widget.handednessCode?.toDouble(),
      traumaFlag: widget.traumaFlag?.toDouble(),
      phq9Total: _phq9?.toDouble(),
      gad7Total: _gad7?.toDouble(),
      mmseTotal: widget.mmseTotal?.toDouble(),
    );
  }

  /// Inputs the model had no measurement for, named for the clinician.
  List<String> get _missingInputs => [
        if (widget.participant.age == null) 'Age',
        if (_phq9 == null) 'PHQ-9',
        if (_gad7 == null) 'GAD-7',
        if (widget.mmseTotal == null) 'MMSE',
      ];

  /// Reads a total score for a questionnaire from the patient's latest session.
  Future<int?> _latestScore(SessionRepository sessions, String testId) async {
    final metrics = await sessions.getLatestMetricsForParticipantTest(
      participantId: widget.participant.id,
      clientId: widget.clientId,
      testId: testId,
    );
    final v = metrics?['totalScore'];
    return v is num ? v.round() : null;
  }

  Future<DashboardPrediction> _loadAndPredict() async {
    final sessions = SessionRepository();
    // Override wins; otherwise pull the most recent kiosk session score.
    _phq9 = widget.phq9Total ?? await _latestScore(sessions, TestIds.phq9);
    _gad7 = widget.gad7Total ?? await _latestScore(sessions, TestIds.gad7);

    final service = FederatedPredictionService(
      client: FederatedClient(baseUrl: widget.serverBaseUrl),
      featureBuilder: MindcheckFeatureBuilder(),
    );
    return service.predictForParticipant(
      participantId: widget.participant.id,
      questionnaire: _questionnaire(),
      daysSinceV1: _daysSinceV1,
    );
  }

  void _run() {
    setState(() => _future = _loadAndPredict());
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
    final theme = Theme.of(context);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Container(
          width: double.infinity,
          padding: const EdgeInsets.all(12),
          margin: const EdgeInsets.only(bottom: 16),
          decoration: BoxDecoration(
            color: theme.colorScheme.errorContainer.withValues(alpha: 0.55),
            borderRadius: BorderRadius.circular(8),
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: [
                  const Icon(Icons.science_outlined, size: 18),
                  const SizedBox(width: 8),
                  Text(
                    'Development stage — do not use for care decisions',
                    style: theme.textTheme.bodyMedium
                        ?.copyWith(fontWeight: FontWeight.w700),
                  ),
                ],
              ),
              const SizedBox(height: 6),
              const Text(
                'The model is seeded from 28 patients and has not been '
                'validated on unseen data. This number is shown to exercise '
                'the pipeline, not to guide treatment.',
              ),
            ],
          ),
        ),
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
            Chip(
              label: Text(
                'Inputs measured: ${(r.measuredFraction * 100).round()}%',
              ),
            ),
            Chip(label: Text('Layer: ${r.layerUsed}')),
            Chip(label: Text('Model v${r.modelVersion}')),
          ],
        ),
        if (r.mindCheckIgnored) ...[
          const SizedBox(height: 12),
          Container(
            width: double.infinity,
            padding: const EdgeInsets.all(12),
            decoration: BoxDecoration(
              color: theme.colorScheme.surfaceContainerHighest
                  .withValues(alpha: 0.6),
              borderRadius: BorderRadius.circular(8),
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    const Icon(Icons.cloud_upload_outlined, size: 18),
                    const SizedBox(width: 8),
                    Expanded(
                      child: Text(
                        'MindCheck data is being collected, not yet used',
                        style: theme.textTheme.bodyMedium
                            ?.copyWith(fontWeight: FontWeight.w600),
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 6),
                const Text(
                  'The current model carries no weight for EMA, journal or '
                  'game inputs — it was seeded from patients who had none. '
                  'This estimate comes from the questionnaire fields alone. '
                  'The entries are stored so a future model can learn from '
                  'them.',
                ),
              ],
            ),
          ),
        ],
        if (_missingInputs.isNotEmpty) ...[
          const SizedBox(height: 12),
          Container(
            width: double.infinity,
            padding: const EdgeInsets.all(12),
            decoration: BoxDecoration(
              color: Theme.of(context)
                  .colorScheme
                  .errorContainer
                  .withValues(alpha: 0.4),
              borderRadius: BorderRadius.circular(8),
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    const Icon(Icons.info_outline, size: 18),
                    const SizedBox(width: 8),
                    Expanded(
                      child: Text(
                        'Not measured: ${_missingInputs.join(', ')}',
                        style: const TextStyle(fontWeight: FontWeight.w600),
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 6),
                const Text(
                  'These were treated as population averages, so they neither '
                  'raise nor lower this estimate. Run a kiosk session to base '
                  'it on the patient\'s own scores.',
                ),
              ],
            ),
          ),
        ],
        const SizedBox(height: 12),
        Text(
          'Research use only — guidance, not a diagnosis. Small-sample prototype.',
          style: Theme.of(context).textTheme.bodySmall,
        ),
      ],
    );
  }
}
