/// Maps Firebase Auth error codes to human-readable Arabic/English messages.
class FirebaseAuthExceptions {
  FirebaseAuthExceptions._();

  static String fromCode(String code) {
    switch (code) {
      // ── Login ──────────────────────────────────────────────────────────
      case 'user-not-found':
        return 'No account found with this email address.';
      case 'wrong-password':
        return 'Incorrect password. Please try again.';
      case 'invalid-credential':
        return 'Invalid email or password.';
      case 'user-disabled':
        return 'This account has been disabled. Contact support.';
      case 'too-many-requests':
        return 'Too many failed attempts. Please wait a moment and try again.';
      case 'invalid-email':
        return 'The email address is not valid.';

      // ── Register ───────────────────────────────────────────────────────
      case 'email-already-in-use':
        return 'An account with this email already exists.';
      case 'weak-password':
        return 'Password is too weak. Use at least 6 characters.';
      case 'operation-not-allowed':
        return 'Email/password sign-in is not enabled.';

      // ── Network ────────────────────────────────────────────────────────
      case 'network-request-failed':
        return 'No internet connection. Please check your network.';

      // ── Google Sign-In ─────────────────────────────────────────────────
      case 'account-exists-with-different-credential':
        return 'An account already exists with a different sign-in method.';
      case 'popup-closed-by-user':
        return 'Sign-in was cancelled.';

      default:
        return 'Authentication failed. Please try again.';
    }
  }
}
