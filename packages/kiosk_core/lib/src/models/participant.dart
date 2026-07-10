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
  final DateTime? createdAt;
  final DateTime? registeredAt;

  bool get isRegistered => registeredAt != null && name.trim().isNotEmpty;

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
