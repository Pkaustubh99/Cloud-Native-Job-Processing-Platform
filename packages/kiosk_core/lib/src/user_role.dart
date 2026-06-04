enum UserRole {
  admin,
  physician;

  static UserRole? fromString(String? value) {
    switch (value) {
      case 'admin':
        return UserRole.admin;
      case 'physician':
        return UserRole.physician;
      default:
        return null;
    }
  }

  String get firestoreValue => name;
}
