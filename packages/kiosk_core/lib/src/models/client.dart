class Client {
  const Client({
    required this.id,
    required this.name,
    this.joinCode,
    this.createdAt,
  });

  final String id;
  final String name;

  /// Code therapists use to self-register into this clinic. Null for clinics
  /// created before join codes existed — regenerate one from the admin app.
  final String? joinCode;
  final DateTime? createdAt;

  factory Client.fromMap(String id, Map<String, dynamic> data) {
    return Client(
      id: id,
      name: data['name'] as String? ?? '',
      joinCode: data['joinCode'] as String?,
      createdAt: _parseTimestamp(data['createdAt']),
    );
  }

  Map<String, dynamic> toMap() => {
        'name': name,
        if (joinCode != null) 'joinCode': joinCode,
        if (createdAt != null) 'createdAt': createdAt,
      };

  static DateTime? _parseTimestamp(dynamic value) {
    if (value == null) return null;
    if (value is DateTime) return value;
    // Firestore Timestamp handled in data layer when needed.
    return null;
  }
}
