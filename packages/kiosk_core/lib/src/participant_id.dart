/// Normalizes participant IDs (phone numbers) to digits-only storage.
class ParticipantId {
  ParticipantId._();

  static String normalize(String raw) {
    return raw.replaceAll(RegExp(r'\D'), '');
  }

  static bool isValid(String raw) {
    final digits = normalize(raw);
    return digits.length >= 10 && digits.length <= 15;
  }
}
