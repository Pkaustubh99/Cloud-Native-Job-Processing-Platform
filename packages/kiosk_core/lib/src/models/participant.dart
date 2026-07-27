import 'participant_consent.dart';

class Participant {
  const Participant({
    required this.id,
    required this.clientId,
    this.phone = '',
    this.displayName = '',
    this.name = '',
    this.age,
    this.gender = '',
    this.authUid = '',
    this.generalConsent = const ConsentRecord(accepted: false),
    this.researchConsent = const ConsentRecord(accepted: false),
    this.assignedTestIds = const [],
    this.treatmentOutcome = '',
    this.createdAt,
    this.registeredAt,
  });

  /// Participant ID (digits-only phone number).
  final String id;
  final String clientId;
  final String phone;
  final String displayName;
  final String name;
  final int? age;
  final String gender;
  final String authUid;
  final ConsentRecord generalConsent;
  final ConsentRecord researchConsent;

  /// Tests assigned to THIS patient specifically. Empty means "use the
  /// physician's default template" (the clinic-wide set the physician configured).
  final List<String> assignedTestIds;

  /// The patient's actual treatment response, recorded by the clinician at
  /// follow-up. This is the supervised LABEL the model trains on:
  /// [outcomeResponder] = responded, [outcomeNonResponder] = did not. Empty
  /// means "not yet known" — such patients are collected but can't train a model.
  final String treatmentOutcome;

  final DateTime? createdAt;
  final DateTime? registeredAt;

  static const outcomeResponder = 'responder';
  static const outcomeNonResponder = 'non_responder';

  bool get isRegistered => registeredAt != null && name.trim().isNotEmpty;

  /// True when this patient has their own assessment set (vs the default).
  bool get hasCustomAssessment => assignedTestIds.isNotEmpty;

  /// True when a treatment outcome has been recorded (i.e. this patient can be
  /// used as a labeled training example).
  bool get hasOutcome =>
      treatmentOutcome == outcomeResponder ||
      treatmentOutcome == outcomeNonResponder;

  /// The training label: 1 = responder, 0 = non-responder, null = not yet known.
  int? get outcomeLabel => treatmentOutcome == outcomeResponder
      ? 1
      : treatmentOutcome == outcomeNonResponder
          ? 0
          : null;

  bool get hasGeneralConsent => generalConsent.isRecorded && generalConsent.accepted;

  bool get hasResearchConsent =>
      researchConsent.isRecorded &&
      researchConsent.accepted &&
      researchConsent.optedOutAt == null;

  bool get isBlockedByConsent =>
      generalConsent.isRecorded && !generalConsent.accepted;

  /// Label for lists: [name] when set, otherwise [id].
  String get label {
    final n = name.trim();
    if (n.isNotEmpty) return n;
    final d = displayName.trim();
    if (d.isNotEmpty) return d;
    return id;
  }

  factory Participant.fromMap(String id, Map<String, dynamic> data) {
    return Participant(
      id: id,
      clientId: data['clientId'] as String? ?? '',
      phone: data['phone'] as String? ?? id,
      displayName: data['displayName'] as String? ?? '',
      name: data['name'] as String? ?? '',
      age: data['age'] as int?,
      gender: data['gender'] as String? ?? '',
      authUid: data['authUid'] as String? ?? '',
      generalConsent: ConsentRecord.fromMap(
        data['generalConsent'] as Map<String, dynamic>?,
      ),
      researchConsent: ConsentRecord.fromMap(
        data['researchConsent'] as Map<String, dynamic>?,
      ),
      assignedTestIds: (data['assignedTestIds'] as List?)
              ?.map((e) => e.toString())
              .toList() ??
          const [],
      treatmentOutcome: data['treatmentOutcome'] as String? ?? '',
      createdAt: null,
      registeredAt: _parseDate(data['registeredAt']),
    );
  }

  Map<String, dynamic> toMap() => {
        'clientId': clientId,
        'phone': phone.isNotEmpty ? phone : id,
        if (displayName.isNotEmpty) 'displayName': displayName,
        if (name.isNotEmpty) 'name': name,
        if (age != null) 'age': age,
        if (gender.isNotEmpty) 'gender': gender,
        if (authUid.isNotEmpty) 'authUid': authUid,
        if (generalConsent.isRecorded) 'generalConsent': generalConsent.toMap(),
        if (researchConsent.isRecorded) 'researchConsent': researchConsent.toMap(),
        if (registeredAt != null) 'registeredAt': registeredAt,
      };

  Participant copyWith({
    String? displayName,
    String? phone,
    String? name,
    int? age,
    String? gender,
    String? authUid,
    ConsentRecord? generalConsent,
    ConsentRecord? researchConsent,
    List<String>? assignedTestIds,
    String? treatmentOutcome,
    DateTime? registeredAt,
  }) {
    return Participant(
      id: id,
      clientId: clientId,
      phone: phone ?? this.phone,
      displayName: displayName ?? this.displayName,
      name: name ?? this.name,
      age: age ?? this.age,
      gender: gender ?? this.gender,
      authUid: authUid ?? this.authUid,
      generalConsent: generalConsent ?? this.generalConsent,
      researchConsent: researchConsent ?? this.researchConsent,
      assignedTestIds: assignedTestIds ?? this.assignedTestIds,
      treatmentOutcome: treatmentOutcome ?? this.treatmentOutcome,
      createdAt: createdAt,
      registeredAt: registeredAt ?? this.registeredAt,
    );
  }

  static DateTime? _parseDate(dynamic value) {
    if (value == null) return null;
    if (value is DateTime) return value;
    final dynamic milliseconds = value.millisecondsSinceEpoch;
    if (milliseconds is int) {
      return DateTime.fromMillisecondsSinceEpoch(milliseconds);
    }
    return null;
  }
}
