import 'package:cloud_firestore/cloud_firestore.dart';

import 'collections.dart';

/// One day of a patient's MindCheck activity, assembled from the three
/// subcollections MindCheck writes.
class MindCheckDay {
  MindCheckDay({required this.date});

  final String date;

  /// EMA answers keyed by question ("mood", "distress", …). When a patient
  /// answers morning and evening the values are averaged.
  final Map<String, double> ema = {};

  /// Number of EMA check-ins recorded that day.
  int emaEntries = 0;

  /// Every journal entry written that day. A patient may write more than once,
  /// and collapsing them to one would hide clinical material.
  final List<MindCheckJournal> journals = [];

  /// Standardised questionnaire totals recorded that day (PHQ-9, GAD-7, ...).
  final Map<String, num> questionnaires = {};

  /// Per-item breakdown for each questionnaire recorded that day — the
  /// question text and the option the patient picked. A clinician reviewing
  /// "PHQ-9: 4" has no way to see which items drove that score without this.
  final Map<String, List<MindCheckQAItem>> questionnaireItems = {};

  /// Raw EMA question/answer pairs, one list per check-in (a patient may check
  /// in more than once a day).
  final List<List<MindCheckQAItem>> emaResponses = [];

  /// Each game session played, in the order stored. Repeated plays of the same
  /// game are separate entries rather than the last one winning.
  final List<MindCheckGame> games = [];

  bool get isEmpty =>
      ema.isEmpty && journals.isEmpty && games.isEmpty &&
      questionnaires.isEmpty;

  /// Same as isEmpty; item-level detail never exists without a matching
  /// summary entry, so it does not need to factor into emptiness on its own.
}

/// Read access to MindCheck patient data for clinician-facing views.
///
/// Until now these subcollections were consumed only by
/// MindCheckFeatureBuilder to compute a prediction, so a clinician could see
/// the resulting probability but none of the entries behind it.
/// One question and the patient's answer, in plain text.
class MindCheckQAItem {
  MindCheckQAItem({required this.question, required this.answer});

  final String question;
  final String answer;
}

/// A single journal entry.
class MindCheckJournal {
  MindCheckJournal({required this.text, required this.emotions});

  final String text;
  final List<String> emotions;
}

/// A single game session.
class MindCheckGame {
  MindCheckGame({required this.type, required this.metrics});

  final String type;
  final Map<String, num> metrics;
}

class MindCheckRepository {
  MindCheckRepository({FirebaseFirestore? firestore})
      : _db = firestore ?? FirebaseFirestore.instance;

  final FirebaseFirestore _db;

  static final _datePattern = RegExp(r'^\d{4}-\d{2}-\d{2}');
  static final _epochPattern = RegExp(r'^(\d{13})');

  static const _months = {
    'jan': 1, 'feb': 2, 'mar': 3, 'apr': 4, 'may': 5, 'jun': 6,
    'jul': 7, 'aug': 8, 'sep': 9, 'oct': 10, 'nov': 11, 'dec': 12,
  };

  DocumentReference<Map<String, dynamic>> _participant(String id) =>
      _db.collection(FirestoreCollections.participants).doc(id);

  static String _iso(DateTime d) =>
      '${d.year.toString().padLeft(4, '0')}-'
      '${d.month.toString().padLeft(2, '0')}-'
      '${d.day.toString().padLeft(2, '0')}';

  /// MindCheck writes dates in whatever form the originating screen used:
  /// EMA uses `2026-07-20`, journals use `Jul 20, 2026`, and games carry no
  /// date at all (their id is `{date}-{type}` or `{epochMillis}-{rand}`).
  /// Anything unparsed would silently drop the entry from the clinician's view,
  /// so every known shape is handled here rather than assuming one.
  static String? _dateOf(String docId, Map<String, dynamic> data) {
    final field = data['date'];

    if (field is Timestamp) return _iso(field.toDate());
    if (field is DateTime) return _iso(field);

    if (field is String && field.trim().isNotEmpty) {
      final s = field.trim();
      if (_datePattern.hasMatch(s)) return s.substring(0, 10);

      // "Jul 20, 2026" / "20 Jul 2026" / "July 20 2026"
      final words = s.toLowerCase().replaceAll(',', ' ').split(RegExp(r'\s+'));
      int? month, day, year;
      for (final w in words) {
        if (w.length >= 3 && _months.containsKey(w.substring(0, 3))) {
          month ??= _months[w.substring(0, 3)];
          continue;
        }
        final n = int.tryParse(w);
        if (n == null) continue;
        if (n >= 1000) {
          year ??= n;
        } else if (n >= 1 && n <= 31) {
          day ??= n;
        }
      }
      if (month != null && day != null && year != null) {
        return _iso(DateTime(year, month, day));
      }

      final parsed = DateTime.tryParse(s);
      if (parsed != null) return _iso(parsed);
    }

    final iso = _datePattern.firstMatch(docId);
    if (iso != null) return iso.group(0);

    // Journal ids are `{epochMillis}-{random}`.
    final epoch = _epochPattern.firstMatch(docId);
    if (epoch != null) {
      final ms = int.tryParse(epoch.group(1)!);
      if (ms != null) {
        return _iso(DateTime.fromMillisecondsSinceEpoch(ms));
      }
    }

    return null;
  }

  static num? _num(Object? v) {
    if (v is num) return v;
    if (v is String) return num.tryParse(v);
    return null;
  }

  /// "distress" -> "Distress"; EMA keys are short slugs, unlike the full
  /// question text questionnaires carry, so this is a lighter touch than a
  /// real question label.
  static String _pretty(String key) {
    final spaced = key.replaceAll('_', ' ');
    return spaced.isEmpty
        ? key
        : '${spaced[0].toUpperCase()}${spaced.substring(1)}';
  }

  /// Exposed for tests: date resolution is the piece most likely to silently
  /// drop real entries when MindCheck changes a format.
  static String? debugDateOf(String docId, Map<String, dynamic> data) =>
      _dateOf(docId, data);

  /// Most recent day first. Returns an empty list when the patient has never
  /// used MindCheck, which the UI distinguishes from a load failure.
  Future<List<MindCheckDay>> fetchForParticipant(String participantId) async {
    final base = _participant(participantId);

    final results = await Future.wait([
      base.collection('mc_ema').get(),
      base.collection('mc_journal').get(),
      base.collection('mc_games').get(),
      base.collection('mc_questionnaires').get(),
    ]);

    final days = <String, MindCheckDay>{};
    MindCheckDay dayFor(String date) =>
        days.putIfAbsent(date, () => MindCheckDay(date: date));

    // EMA — sum then divide, so two check-ins on one day average rather than
    // the later one silently overwriting the earlier.
    final emaSums = <String, Map<String, List<num>>>{};
    for (final doc in results[0].docs) {
      final data = doc.data();
      final date = _dateOf(doc.id, data);
      if (date == null) continue;
      final day = dayFor(date);
      day.emaEntries++;

      final questions = data['questions'];
      if (questions is! List) continue;
      final items = <MindCheckQAItem>[];
      for (final q in questions) {
        if (q is! Map) continue;
        final key = (q['key'] ??
                q['id'] ??
                q['questionId'] ??
                q['question_text'] ??
                '')
            .toString();
        final value = _num(q['value'] ?? q['response'] ?? q['answer']);
        if (key.isEmpty || value == null) continue;
        (emaSums[date] ??= {}).putIfAbsent(key, () => []).add(value);
        items.add(MindCheckQAItem(question: _pretty(key), answer: '$value'));
      }
      if (items.isNotEmpty) day.emaResponses.add(items);
    }
    emaSums.forEach((date, byKey) {
      final day = dayFor(date);
      byKey.forEach((key, values) {
        day.ema[key] =
            values.fold<num>(0, (a, b) => a + b) / values.length;
      });
    });

    for (final doc in results[1].docs) {
      final data = doc.data();
      final date = _dateOf(doc.id, data);
      if (date == null) continue;
      final day = dayFor(date);
      final text = data['journal_text'] ?? data['text'] ?? data['entry'];
      if (text is! String || text.trim().isEmpty) continue;
      final emotions = data['emotions'];
      day.journals.add(MindCheckJournal(
        text: text.trim(),
        emotions: emotions is List
            ? emotions.map((e) => e.toString()).toList()
            : const [],
      ));
    }

    for (final doc in results[2].docs) {
      final data = doc.data();
      final date = _dateOf(doc.id, data);
      if (date == null) continue;
      if (data['played'] == false) continue;
      final type = (data['game_type'] ?? 'game').toString();
      final metrics = data['metrics'];
      if (metrics is! Map) continue;
      final parsed = <String, num>{};
      metrics.forEach((k, v) {
        final n = _num(v);
        if (n != null) parsed[k.toString()] = n;
      });
      if (parsed.isNotEmpty) {
        dayFor(date).games.add(MindCheckGame(type: type, metrics: parsed));
      }
    }

    for (final doc in results[3].docs) {
      final data = doc.data();
      final date = _dateOf(doc.id, data);
      if (date == null) continue;
      final day = dayFor(date);
      for (final field in const {
        'phq9_items': 'PHQ-9',
        'gad7_items': 'GAD-7',
        'pss_items': 'PSS',
        'rses_items': 'RSES',
      }.entries) {
        final raw = data[field.key];
        if (raw is! List) continue;
        final items = <MindCheckQAItem>[];
        for (final item in raw) {
          if (item is! Map) continue;
          final q = item['question'];
          final a = item['answer'];
          if (q is! String || a == null) continue;
          items.add(MindCheckQAItem(question: q, answer: a.toString()));
        }
        if (items.isNotEmpty) day.questionnaireItems[field.value] = items;
      }
      for (final entry in const {
        'phq9_total': 'PHQ-9',
        'gad7_total': 'GAD-7',
        'pss_total': 'PSS',
        'rses_total': 'RSES',
      }.entries) {
        final v = _num(data[entry.key]);
        if (v != null) day.questionnaires[entry.value] = v;
      }
    }

    final list = days.values.where((d) => !d.isEmpty).toList()
      ..sort((a, b) => b.date.compareTo(a.date));
    return list;
  }
}
