class Validators {
  Validators._();

  // ── Email ─────────────────────────────────────────────────────────────────
  // Rules: not empty · valid format (standard RFC-5322 simplified)
  static String? email(String? value) {
    if (value == null || value.trim().isEmpty) {
      return 'Email is required';
    }
    final trimmed = value.trim();
    final emailRegex = RegExp(
      r'^[a-zA-Z0-9._%+\-]+@[a-zA-Z0-9.\-]+\.[a-zA-Z]{2,}$',
    );
    if (!emailRegex.hasMatch(trimmed)) {
      return 'Enter a valid email (e.g. name@example.com)';
    }
    return null;
  }

  // ── Password ──────────────────────────────────────────────────────────────
  // Rules: not empty · min 6 chars (Firebase minimum) · max 64 chars
  // No uppercase or number requirement — keeps UX smooth
  static String? password(String? value) {
    if (value == null || value.isEmpty) {
      return 'Password is required';
    }
    if (value.length < 6) {
      return 'Password must be at least 6 characters';
    }
    if (value.length > 64) {
      return 'Password must be less than 64 characters';
    }
    if (value.contains(' ')) {
      return 'Password cannot contain spaces';
    }
    return null;
  }

  // ── Full Name ─────────────────────────────────────────────────────────────
  // Rules: not empty · min 2 chars · max 50 · letters & spaces only
  static String? name(String? value) {
    if (value == null || value.trim().isEmpty) {
      return 'Name is required';
    }
    final trimmed = value.trim();
    if (trimmed.length < 2) {
      return 'Name must be at least 2 characters';
    }
    if (trimmed.length > 50) {
      return 'Name must be less than 50 characters';
    }
    final nameRegex = RegExp(r"^[a-zA-Z\u0600-\u06FF\s'\-]+$");
    if (!nameRegex.hasMatch(trimmed)) {
      return 'Name can only contain letters and spaces';
    }
    return null;
  }
}
