enum UserRole {
  admin,
  physician,
  patient;

  static UserRole? fromString(String? value) {
    switch (value) {
      case 'admin':
        return UserRole.admin;
      case 'physician':
        return UserRole.physician;
      case 'patient':
        return UserRole.patient;
      default:
        return null;
    }
  }

  String get firestoreValue => name;
}
