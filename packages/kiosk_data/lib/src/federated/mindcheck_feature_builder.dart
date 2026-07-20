import 'package:cloud_firestore/cloud_firestore.dart';

/// Assembles the model's feature vector for one participant, in the EXACT order
/// defined by the server contract (`FEATURE_SPECS`). Reads the patient's daily
/// MindCheck data from the shared Firestore under participants/{id}/mc_*.
///
/// Feature order (questionnaire+ema, 20 features):
///   0  age_years              8  ema_mood_avg          14 journal_negative_ratio
///   1  gender_code            9  ema_distress_avg      15 journal_positive_ratio
///   2  handedness_code       10  ema_energy_avg        16 games_session_count
///   3  trauma_flag           11  ema_sleep_avg         17 games_attention_accuracy
///   4  phq9_total            12  ema_completion_rate   18 games_memory_span
///   5  gad7_total            13  journal_entry_count   19 games_reaction_time_sec
///   6  mmse_total
///   7  days_since_v1
///
/// NOTE (prototype): the EMA/journal→feature mapping uses simple aggregates with
/// neutral defaults where MindCheck's EMA question schema isn't yet pinned down.
/// Accuracy isn't the goal here — a correctly-shaped, working feature vector is.
class MindcheckFeatureBuilder {
  MindcheckFeatureBuilder({FirebaseFirestore? firestore})
      : _db = firestore ?? FirebaseFirestore.instance;

  final FirebaseFirestore _db;

  static const positiveEmotions = {
    'happy', 'calm', 'grateful', 'hopeful', 'content', 'excited', 'relaxed'
  };
  static const negativeEmotions = {
    'sad', 'anxious', 'angry', 'stressed', 'tired', 'lonely', 'hopeless', 'worried'
  };

  /// Builds the full feature vector. `questionnaire` carries the values collected
  /// on the Kiosk this visit; the MindCheck part is read from Firestore.
  Future<List<double>> build({
    required String participantId,
    required QuestionnaireFeatures questionnaire,
    required int daysSinceV1,
  }) async {
    final base = _db.collection('participants').doc(participantId);

    final emaSnap = await base.collection('mc_ema').get();
    final journalSnap = await base.collection('mc_journal').get();
    final gamesSnap = await base.collection('mc_games').get();

    // ── EMA aggregates ──
    final emaDates = <String>{};
    var moodSum = 0.0, distressSum = 0.0, energySum = 0.0, sleepSum = 0.0;
    var emaCount = 0;
    for (final d in emaSnap.docs) {
      final data = d.data();
      emaDates.add((data['date'] ?? '').toString());
      final qs = (data['questions'] as List?) ?? const [];
      for (final q in qs) {
        final m = (q as Map).cast<String, dynamic>();
        // MindCheck stores { question_text, response }; the seed uses { key, value }.
        // Accept both so real data and test data map correctly.
        final v = _numOrNull(m['value'] ?? m['response'] ?? m['answer'] ?? m['score']);
        final id = (m['id'] ?? m['key'] ?? m['questionId'] ?? m['question_text'] ?? '')
            .toString()
            .toLowerCase();
        if (v == null) continue;
        emaCount++;
        if (id.contains('mood')) moodSum += v;
        else if (id.contains('distress') || id.contains('anx')) distressSum += v;
        else if (id.contains('energy')) energySum += v;
        else if (id.contains('sleep')) sleepSum += v;
        else moodSum += v; // fallback bucket
      }
    }
    final emaDays = emaDates.length;
    // A patient who logged nothing over a known window genuinely has 0%
    // completion; an unknown window is not measurable at all.
    final completion =
        daysSinceV1 > 0 ? emaDays / daysSinceV1 : double.nan;
    // No check-ins means we have no mood/distress reading — not a reading of
    // zero. NaN standardizes to the population mean; 0.0 would tell the model
    // this patient reported the lowest possible mood.
    double avg(double s) => emaCount > 0 ? s / emaCount : double.nan;

    // ── Journal aggregates ──
    final journalCount = journalSnap.docs.length;
    var pos = 0, neg = 0, emoTotal = 0;
    for (final d in journalSnap.docs) {
      final emotions = ((d.data()['emotions'] as List?) ?? const [])
          .map((e) => e.toString().toLowerCase());
      for (final e in emotions) {
        emoTotal++;
        if (positiveEmotions.contains(e)) pos++;
        if (negativeEmotions.contains(e)) neg++;
      }
    }
    // No tagged emotions means the ratio is undefined, not 0% negative.
    final negRatio = emoTotal > 0 ? neg / emoTotal : double.nan;
    final posRatio = emoTotal > 0 ? pos / emoTotal : double.nan;

    // ── Games aggregates ──
    final gamesCount = gamesSnap.docs.length;
    var attnSum = 0.0, memSum = 0.0, rtSum = 0.0, attnN = 0, memN = 0, rtN = 0;
    for (final d in gamesSnap.docs) {
      final metrics = ((d.data()['metrics'] as Map?) ?? const {})
          .cast<String, dynamic>();
      // MindCheck's real metric keys (per game): accuracy (0-100 %),
      // averageReactionTime (ms), averageSpan / longestSpan. Fallbacks kept for
      // other possible shapes. Units are normalized: accuracy -> 0..1, RT -> sec.
      final attn = _numOrNull(metrics['accuracy'] ?? metrics['attention_accuracy']);
      final mem = _numOrNull(metrics['averageSpan'] ??
          metrics['longestSpan'] ??
          metrics['memory_span'] ??
          metrics['span']);
      final rt = _numOrNull(metrics['averageReactionTime'] ??
          metrics['reaction_time_sec'] ??
          metrics['reaction_time']);
      if (attn != null) { attnSum += attn > 1 ? attn / 100.0 : attn; attnN++; }
      if (mem != null) { memSum += mem; memN++; }
      if (rt != null) { rtSum += rt > 20 ? rt / 1000.0 : rt; rtN++; }
    }

    // NaN = not measured. Counts stay real numbers: zero journals is a fact,
    // whereas an average with nothing to average is an absence.
    return [
      questionnaire.ageYears ?? double.nan,
      questionnaire.genderCode ?? double.nan,
      questionnaire.handednessCode ?? double.nan,
      questionnaire.traumaFlag ?? double.nan,
      questionnaire.phq9Total ?? double.nan,
      questionnaire.gad7Total ?? double.nan,
      questionnaire.mmseTotal ?? double.nan,
      daysSinceV1.toDouble(),
      avg(moodSum),
      avg(distressSum),
      avg(energySum),
      avg(sleepSum),
      completion,
      journalCount.toDouble(),
      negRatio,
      posRatio,
      gamesCount.toDouble(),
      attnN > 0 ? attnSum / attnN : double.nan,
      memN > 0 ? memSum / memN : double.nan,
      rtN > 0 ? rtSum / rtN : double.nan,
    ];
  }

  static double? _numOrNull(dynamic v) {
    if (v is num) return v.toDouble();
    if (v is String) return double.tryParse(v);
    return null;
  }
}

/// Questionnaire values collected on the Kiosk this visit.
/// Clinician-collected inputs. A null field means "not measured" and is passed
/// to the model as NaN, which standardizes to the population mean rather than
/// asserting a score of zero. Never substitute 0 for an absent measurement —
/// see FederatedMlp._standardize.
class QuestionnaireFeatures {
  QuestionnaireFeatures({
    this.ageYears,
    this.genderCode, // 1=M, 0=F
    this.handednessCode, // 1=R, 0=L
    this.traumaFlag, // 1/0
    this.phq9Total,
    this.gad7Total,
    this.mmseTotal,
  });

  final double? ageYears;
  final double? genderCode;
  final double? handednessCode;
  final double? traumaFlag;
  final double? phq9Total;
  final double? gad7Total;
  final double? mmseTotal;

  /// True when no clinician-collected score is present, so callers can label
  /// the prediction as resting on MindCheck data alone.
  bool get hasNoClinicalScores =>
      phq9Total == null && gad7Total == null && mmseTotal == null;
}
