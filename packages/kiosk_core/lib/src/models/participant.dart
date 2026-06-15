class Participant {
  const Participant({
    required this.id,
    required this.clientId,
    this.displayName = '',
    this.createdAt,
  });

  /// Global participant ID (document id).
  final String id;
  final String clientId;

  /// Optional friendly name set by the physician.
  final String displayName;
  final DateTime? createdAt;

  /// Label for lists: [displayName] when set, otherwise [id].
  String get label =>
      displayName.trim().isNotEmpty ? displayName.trim() : id;

  factory Participant.fromMap(String id, Map<String, dynamic> data) {
    return Participant(
      id: id,
      clientId: data['clientId'] as String? ?? '',
      displayName: data['displayName'] as String? ?? '',
      createdAt: null,
    );
  }

  Map<String, dynamic> toMap() => {
        'clientId': clientId,
        'displayName': displayName,
      };

  Participant copyWith({String? displayName}) {
    return Participant(
      id: id,
      clientId: clientId,
      displayName: displayName ?? this.displayName,
      createdAt: createdAt,
    );
  }
}
