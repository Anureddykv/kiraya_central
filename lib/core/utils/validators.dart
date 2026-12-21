class Validators {
  Validators._();

  static bool isValidEmail(String? email) {
    if (email == null || email.trim().isEmpty) return false;
    final emailRegex = RegExp(r'^[^\s@]+@[^\s@]+\.[^\s@]{2,}$');
    return emailRegex.hasMatch(email.trim());
  }

  static String? validatePassword(String? password) {
    if (password == null || password.trim().isEmpty) {
      return 'Please enter a password';
    }
    final val = password.trim();
    if (val.length < 8) {
      return 'Password must be at least 8 characters long';
    }
    if (!RegExp(r'[a-zA-Z]').hasMatch(val)) {
      return 'Password must contain at least one letter';
    }
    if (!RegExp(r'\d').hasMatch(val)) {
      return 'Password must contain at least one number';
    }
    if (!RegExp(r'[!@#$%^&*(),.?":{}|<>\-_=+]').hasMatch(val)) {
      return 'Password must contain at least one special symbol';
    }
    return null;
  }

  /// The server's rule: at least ten digits, whatever sits between them.
  static bool isValidPhone(String? phone) =>
      (phone ?? '').replaceAll(RegExp(r'\D'), '').length >= 10;
}
