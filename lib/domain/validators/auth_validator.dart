class AuthValidator {
  static final _emailRegex = RegExp(
    r'^[a-zA-Z0-9._%+-]+@[a-zA-Z0-9.-]+\.[a-zA-Z]{2,}$',
  );

  static const int minPasswordLength = 6;
  static const int minNameLength = 2;

  String? validateEmail(String? email) {
    if (email == null || email.trim().isEmpty) {
      return 'Email is required';
    }
    if (!_emailRegex.hasMatch(email.trim())) {
      return 'Enter a valid email address';
    }
    return null;
  }

  String? validatePassword(String? password) {
    if (password == null || password.isEmpty) {
      return 'Password is required';
    }
    if (password.length < minPasswordLength) {
      return 'Password must be at least $minPasswordLength characters';
    }
    if (!password.contains(RegExp(r'[0-9]'))) {
      return 'Password must contain at least one digit';
    }
    return null;
  }

  String? validateName(String? name) {
    if (name == null || name.trim().isEmpty) {
      return 'Name is required';
    }
    if (name.trim().length < minNameLength) {
      return 'Name must be at least $minNameLength characters';
    }
    return null;
  }

  bool isRegistrationValid({
    required String email,
    required String password,
    required String name,
  }) {
    return validateEmail(email) == null &&
        validatePassword(password) == null &&
        validateName(name) == null;
  }

  bool isLoginValid({
    required String email,
    required String password,
  }) {
    return validateEmail(email) == null && validatePassword(password) == null;
  }
}
