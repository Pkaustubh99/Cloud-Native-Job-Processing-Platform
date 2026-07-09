/// Synthetic email for Firebase Auth (phone-based participant login).
class PatientAuth {
  PatientAuth._();

  static const String emailDomain = 'participant.kiosk.local';

  static String emailForPhone(String phoneDigits) {
    return '$phoneDigits@$emailDomain';
  }
}
