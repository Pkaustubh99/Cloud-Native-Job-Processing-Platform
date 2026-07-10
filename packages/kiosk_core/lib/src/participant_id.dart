/// Normalizes participant IDs (phone numbers) to digits-only storage.
class ParticipantId {
  ParticipantId._();

  static String normalize(String raw) {
    var digits = raw.replaceAll(RegExp(r'\D'), '');
    digits = digits.replaceFirst(RegExp(r'^0+'), '');
    if (digits.startsWith('91') && digits.length == 12) {
      digits = digits.substring(2);
    }
    return digits;
  }

  static bool isValid(String raw) {
    final digits = normalize(raw);
    return digits.length >= 10 && digits.length <= 15;
  }
}
