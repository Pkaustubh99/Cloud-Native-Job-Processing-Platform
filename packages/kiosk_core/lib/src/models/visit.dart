/// A physical clinic visit, marked by the therapist. Carries a generated,
/// emotionally-evaluated summary of the patient's MindCheck activity for the
/// window since their previous visit.
///
/// The summary is rule-based (built from emotion tags, mood and questionnaire
/// scores) — the patient's journal TEXT is never sent anywhere. Prediction stays
/// a separate, beta feature; this summary is the part meant to be usable now.
class Visit {
  const Visit({
    required this.id,
    required this.clientId,
    required this.physicianId,
    required this.participantId,
    this.note = '',
    this.summaryText = '',
    this.windowDays = 0,
    this.journalCount = 0,
    this.emaCount = 0,
    this.questionnaireCount = 0,
    this.dominantEmotions = const [],
    this.positivePercent,
    this.moodAvg,
    this.emotionalTone = '',
    this.visitDate,
    this.createdAt,
  });

  final String id;
  final String clientId;
  final String physicianId;
  final String participantId;

  /// Optional therapist note for this visit.
  final String note;

  /// The generated narrative summary shown to the therapist.
  final String summaryText;

  /// How many days of activity the summary covers (since the last visit).
  final int windowDays;

  final int journalCount;
  final int emaCount;
  final int questionnaireCount;

  /// Most frequent emotion tags across journals in the window.
  final List<String> dominantEmotions;

  /// Share of tagged emotions that were positive (0–100), or null if none.
  final int? positivePercent;

  /// Average EMA mood over the window (0–10 scale), or null if no check-ins.
  final double? moodAvg;

  /// "mostly positive" / "mixed" / "mostly negative" / "" when unknown.
  final String emotionalTone;

  final DateTime? visitDate;
  final DateTime? createdAt;

  factory Visit.fromMap(String id, Map<String, dynamic> data) {
    return Visit(
      id: id,
      clientId: data['clientId'] as String? ?? '',
      physicianId: data['physicianId'] as String? ?? '',
      participantId: data['participantId'] as String? ?? '',
      note: data['note'] as String? ?? '',
      summaryText: data['summaryText'] as String? ?? '',
      windowDays: (data['windowDays'] as num?)?.toInt() ?? 0,
      journalCount: (data['journalCount'] as num?)?.toInt() ?? 0,
      emaCount: (data['emaCount'] as num?)?.toInt() ?? 0,
      questionnaireCount: (data['questionnaireCount'] as num?)?.toInt() ?? 0,
      dominantEmotions: (data['dominantEmotions'] as List?)
              ?.map((e) => e.toString())
              .toList() ??
          const [],
      positivePercent: (data['positivePercent'] as num?)?.toInt(),
      moodAvg: (data['moodAvg'] as num?)?.toDouble(),
      emotionalTone: data['emotionalTone'] as String? ?? '',
      visitDate: _parseDate(data['visitDate']),
      createdAt: _parseDate(data['createdAt']),
    );
  }

  static DateTime? _parseDate(dynamic value) {
    if (value == null) return null;
    if (value is DateTime) return value;
    try {
      return (value as dynamic).toDate() as DateTime?;
    } catch (_) {
      return null;
    }
  }
}
