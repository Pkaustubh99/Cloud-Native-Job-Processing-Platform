import '../user_role.dart';

class UserProfile {
  const UserProfile({
    required this.uid,
    required this.role,
    this.physicianId,
    this.clientId,
    this.email,
  });

  final String uid;
  final UserRole role;
  final String? physicianId;
  final String? clientId;
  final String? email;

  bool get isAdmin => role == UserRole.admin;
  bool get isPhysician => role == UserRole.physician;

  factory UserProfile.fromMap(String uid, Map<String, dynamic> data) {
    return UserProfile(
      uid: uid,
      role: UserRole.fromString(data['role'] as String?) ?? UserRole.physician,
      physicianId: data['physicianId'] as String?,
      clientId: data['clientId'] as String?,
      email: data['email'] as String?,
    );
  }
}
