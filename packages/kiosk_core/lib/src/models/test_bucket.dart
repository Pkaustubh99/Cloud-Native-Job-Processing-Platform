import 'package:kiosk_core/kiosk_core.dart';

/// Client-scoped preset of tests with a display label for physicians.
class TestBucket {
  const TestBucket({
    required this.id,
    required this.clientId,
    required this.name,
    required this.testIds,
    this.sortOrder = 0,
    this.createdAt,
  });

  final String id;
  final String clientId;
  final String name;
  final List<String> testIds;
  final int sortOrder;
  final DateTime? createdAt;

  factory TestBucket.fromMap(String id, Map<String, dynamic> data) {
    final rawIds = data['testIds'] as List<dynamic>? ?? const [];
    return TestBucket(
      id: id,
      clientId: data['clientId'] as String? ?? '',
      name: data['name'] as String? ?? '',
      testIds: TestIds.normalizeEnabledTestIds(
        rawIds.map((e) => e.toString()).toList(),
      ),
      sortOrder: data['sortOrder'] as int? ?? 0,
      createdAt: _parseTimestamp(data['createdAt']),
    );
  }

  Map<String, dynamic> toMap() => {
        'clientId': clientId,
        'name': name,
        'testIds': testIds,
        'sortOrder': sortOrder,
        if (createdAt != null) 'createdAt': createdAt,
      };

  static DateTime? _parseTimestamp(dynamic value) {
    if (value == null) return null;
    if (value is DateTime) return value;
    return null;
  }
}
