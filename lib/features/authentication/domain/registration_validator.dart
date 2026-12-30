/// Result of evaluating WalletResQ password security rules.
///
/// Only the three approved requirements are enforced:
/// - Minimum 12 characters
/// - At least one digit (0-9)
/// - At least one special character (e.g. ! @ # $ % & *)
class PasswordValidationResult {
  const PasswordValidationResult({
    required this.hasMinLength,
    required this.hasDigit,
    required this.hasSpecialChar,
  });

  final bool hasMinLength;
  final bool hasDigit;
  final bool hasSpecialChar;

  int get satisfiedCount =>
      (hasMinLength ? 1 : 0) + (hasDigit ? 1 : 0) + (hasSpecialChar ? 1 : 0);

  bool get isValid => hasMinLength && hasDigit && hasSpecialChar;
}

/// Pure-Dart validation rules for creating a WalletResQ account.
abstract final class RegistrationValidation {
  static const int minPasswordLength = 12;

  static final RegExp _emailPattern = RegExp(
    r"^[A-Za-z0-9.!#$%&'*+/=?^_`{|}~-]+@[A-Za-z0-9-]+(?:\.[A-Za-z0-9-]+)+$",
  );
  static final RegExp _digitPattern = RegExp(r'[0-9]');
  static final RegExp _specialCharPattern = RegExp(
    r'''[!@#\$%\^&\*\(\),.?":\{\}\|<>_\-+=\[\]\\\/;`~']''',
  );

  static String? validateFullName(String value) {
    if (value.trim().isEmpty) {
      return 'Please enter your full name.';
    }
    return null;
  }

  static String? validateEmail(String value) {
    final trimmed = value.trim();
    if (trimmed.isEmpty) {
      return 'Please enter your email address.';
    }
    if (!_emailPattern.hasMatch(trimmed)) {
      return 'Please enter a valid email address.';
    }
    return null;
  }

  static PasswordValidationResult evaluatePassword(String value) {
    return PasswordValidationResult(
      hasMinLength: value.length >= minPasswordLength,
      hasDigit: _digitPattern.hasMatch(value),
      hasSpecialChar: _specialCharPattern.hasMatch(value),
    );
  }

  static String? validatePassword(String value) {
    if (value.isEmpty) {
      return 'Please enter a password.';
    }
    final result = evaluatePassword(value);
    if (!result.hasMinLength) {
      return 'Password must be at least $minPasswordLength characters.';
    }
    if (!result.hasDigit) {
      return 'Password must include at least one digit (0–9).';
    }
    if (!result.hasSpecialChar) {
      return 'Password must include at least one special character.';
    }
    return null;
  }

  static String? validateConfirmPassword(
    String password,
    String confirmPassword,
  ) {
    if (confirmPassword.isEmpty) {
      return 'Please confirm your password.';
    }
    if (password != confirmPassword) {
      return 'Passwords do not match.';
    }
    return null;
  }

  static bool canSubmit({
    required String fullName,
    required String email,
    required String password,
    required String confirmPassword,
    required bool acceptedTerms,
  }) {
    return validateFullName(fullName) == null &&
        validateEmail(email) == null &&
        validatePassword(password) == null &&
        validateConfirmPassword(password, confirmPassword) == null &&
        acceptedTerms;
  }
}
