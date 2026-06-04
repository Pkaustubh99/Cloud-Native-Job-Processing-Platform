import '../test_ids.dart';

class Physician {
  const Physician({
    required this.id,
    required this.clientId,
    required this.email,
    required this.displayName,
    required this.authUid,
    this.enabledTestIds = TestIds.activeForSessions,
    this.metricVisibility = const {},
    this.createdAt,
  });

  final String id;
  final String clientId;
  final String email;
  final String displayName;
  final String authUid;

  /// Ordered list of tests to run in the kiosk session.
  final List<String> enabledTestIds;

  /// Flat metric keys → visible to physician dashboard.
  final Map<String, bool> metricVisibility;
  final DateTime? createdAt;

  factory Physician.fromMap(String id, Map<String, dynamic> data) {
    return Physician(
      id: id,
      clientId: data['clientId'] as String? ?? '',
      email: data['email'] as String? ?? '',
      displayName: data['displayName'] as String? ?? '',
      authUid: data['authUid'] as String? ?? '',
      enabledTestIds: List<String>.from(
        data['enabledTestIds'] as List? ?? TestIds.activeForSessions,
      ),
      metricVisibility: Map<String, bool>.from(
        (data['metricVisibility'] as Map?)?.map(
              (k, v) => MapEntry(k.toString(), v == true),
            ) ??
            {},
      ),
      createdAt: null,
    );
  }

  Map<String, dynamic> toMap() => {
        'clientId': clientId,
        'email': email,
        'displayName': displayName,
        'authUid': authUid,
        'enabledTestIds': enabledTestIds,
        'metricVisibility': metricVisibility,
      };

  Physician copyWith({
    List<String>? enabledTestIds,
    Map<String, bool>? metricVisibility,
  }) {
    return Physician(
      id: id,
      clientId: clientId,
      email: email,
      displayName: displayName,
      authUid: authUid,
      enabledTestIds: enabledTestIds ?? this.enabledTestIds,
      metricVisibility: metricVisibility ?? this.metricVisibility,
      createdAt: createdAt,
    );
  }
}
