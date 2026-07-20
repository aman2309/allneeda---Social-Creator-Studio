/// Validation utilities for form fields
class Validators {
  Validators._();

  static bool isValidEmail(String email) {
    if (email.trim().isEmpty) return false;
    return RegExp(
      r'^[a-zA-Z0-9._%+-]+@[a-zA-Z0-9.-]+\.[a-zA-Z]{2,}$',
    ).hasMatch(email.trim());
  }

  /// Phone number (digits only, after stripping spaces/dashes)
  static bool isValidPhone(String phone) {
    final digits = phone.replaceAll(RegExp(r'[\s\-\(\)]'), '');
    return RegExp(r'^[0-9]{9,15}$').hasMatch(digits);
  }

  /// Minimum 6 characters (common requirement for passwords)
  static bool isValidPasswordMin6(String password) {
    return password.length >= 6;
  }

  /// Strict: 8+ chars, uppercase, lowercase, number
  static bool isValidPasswordStrict(String password) {
    return RegExp(
      r'^(?=.*[a-z])(?=.*[A-Z])(?=.*\d)[a-zA-Z\d]{8,}$',
    ).hasMatch(password);
  }

  static bool isNotEmpty(String? value) {
    return value != null && value.trim().isNotEmpty;
  }

  static bool hasMinLength(String value, int minLength) {
    return value.length >= minLength;
  }

  static bool hasMaxLength(String value, int maxLength) {
    return value.length <= maxLength;
  }

  /// Returns error message or null if valid
  static String? validateRequired(
    String? value, [
    String fieldName = 'This field',
  ]) {
    if (!isNotEmpty(value)) return '$fieldName is required';
    return null;
  }

  /// Validates email format. Returns null if empty (optional field).
  static String? validateEmail(String? value) {
    if (value == null || value.trim().isEmpty) return null;
    if (!isValidEmail(value)) return 'Please enter a valid email address';
    return null;
  }

  /// Validates required email (empty = error).
  static String? validateRequiredEmail(String? value) {
    if (value == null || value.trim().isEmpty) return 'Email is required';
    if (!isValidEmail(value)) return 'Please enter a valid email address';
    return null;
  }

  static String? validatePhone(String? value) {
    if (value == null || value.trim().isEmpty)
      return 'Phone number is required';
    if (!isValidPhone(value))
      return 'Please enter a valid phone number (9-15 digits)';
    return null;
  }

  /// Optional phone - only validates format if not empty
  static String? validateOptionalPhone(String? value) {
    if (value == null || value.trim().isEmpty) return null;
    if (!isValidPhone(value))
      return 'Please enter a valid phone number (9-15 digits)';
    return null;
  }

  /// Optional website — validates URL shape when not empty (http/https or domain-like).
  static String? validateOptionalWebsite(String? value) {
    if (value == null || value.trim().isEmpty) return null;
    final trimmed = value.trim();
    var spec = trimmed;
    if (!RegExp(r'^[a-zA-Z][a-zA-Z0-9+.-]*:').hasMatch(trimmed)) {
      spec = 'https://$trimmed';
    }
    final uri = Uri.tryParse(spec);
    if (uri == null || !uri.hasAuthority) {
      return 'Please enter a valid website URL';
    }
    final host = uri.host;
    if (host.isEmpty) return 'Please enter a valid website URL';
    final looksLikeIpv4 = RegExp(r'^(\d{1,3}\.){3}\d{1,3}$').hasMatch(host);
    if (!host.contains('.') && host != 'localhost' && !looksLikeIpv4) {
      return 'Please enter a valid website URL';
    }
    return null;
  }

  static String? validatePassword(String? value, {int minLength = 6}) {
    if (value == null || value.isEmpty) return 'Password is required';
    if (value.length < minLength)
      return 'Password must be at least $minLength characters';
    return null;
  }

  static String? validateName(String? value, [String fieldName = 'Name']) {
    if (!isNotEmpty(value)) return '$fieldName is required';
    if (value!.trim().length < 2)
      return '$fieldName must be at least 2 characters';
    return null;
  }
}
