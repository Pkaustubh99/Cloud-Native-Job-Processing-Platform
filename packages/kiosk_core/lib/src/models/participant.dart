class Participant {
  const Participant({
    required this.id,
    required this.clientId,
    this.createdAt,
  });

  /// Global participant ID (document id).
  final String id;
  final String clientId;
  final DateTime? createdAt;

  factory Participant.fromMap(String id, Map<String, dynamic> data) {
    return Participant(
      id: id,
      clientId: data['clientId'] as String? ?? '',
      createdAt: null,
    );
  }

  Map<String, dynamic> toMap() => {
        'clientId': clientId,
      };
}
