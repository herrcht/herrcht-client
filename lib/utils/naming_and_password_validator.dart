enum PasswordStrengthLevel {
  empty,
  weak,
  fair,
  good,
  strong,
}

class PasswordStrengthResult {
  final PasswordStrengthLevel level;
  final double progress;
  final bool meetsMinimumLength;
  final bool hasUpperAndLower;
  final bool hasNumber;
  final bool hasSymbol;

  const PasswordStrengthResult({
    required this.level,
    required this.progress,
    required this.meetsMinimumLength,
    required this.hasUpperAndLower,
    required this.hasNumber,
    required this.hasSymbol,
  });
}

class InputValidators {
  static const int nicknameMinLength = 3;
  static const int nicknameMaxLength = 50;

  static const int colonyNameMinLength = 3;
  static const int colonyNameMaxLength = 40;

  /// Nickname: 3..50 chars, starts/ends with Unicode letter or digit,
  /// allows letters, digits, single spaces, underscores and hyphens.
  static final RegExp _nicknamePattern = RegExp(
    r'^(?!.* {2})[\p{L}\p{N}][\p{L}\p{N} _-]{1,48}[\p{L}\p{N}]$',
    unicode: true,
  );

  /// Colony name: 3..40 chars, starts/ends with Unicode letter or digit,
  /// allows letters, digits, single spaces, hyphens and apostrophes.
  static final RegExp _colonyNamePattern = RegExp(
    r"^(?!.* {2})[\p{L}\p{N}][\p{L}\p{N} '-]{1,38}[\p{L}\p{N}]$",
    unicode: true,
  );

  static final RegExp _emailPattern = RegExp(
    r'^[^\s@]+@[^\s@]+\.[^\s@]+$',
  );

  static bool isValidNickname(String raw) {
    final trimmed = raw.trim();
    if (trimmed.length < nicknameMinLength ||
        trimmed.length > nicknameMaxLength) {
      return false;
    }
    return _nicknamePattern.hasMatch(trimmed);
  }

  static bool isValidColonyName(String raw) {
    final trimmed = raw.trim();
    if (trimmed.length < colonyNameMinLength ||
        trimmed.length > colonyNameMaxLength) {
      return false;
    }
    return _colonyNamePattern.hasMatch(trimmed);
  }

  static bool isValidEmail(String raw) {
    final trimmed = raw.trim();
    return trimmed.isNotEmpty && _emailPattern.hasMatch(trimmed);
  }

  static PasswordStrengthResult evaluatePasswordStrength(String password) {
    if (password.isEmpty) {
      return const PasswordStrengthResult(
        level: PasswordStrengthLevel.empty,
        progress: 0.0,
        meetsMinimumLength: false,
        hasUpperAndLower: false,
        hasNumber: false,
        hasSymbol: false,
      );
    }

    final meetsMin = password.length >= 6;
    final hasLongLength = password.length >= 10;
    final hasUpper = RegExp(r'[A-Z]').hasMatch(password);
    final hasLower = RegExp(r'[a-z]').hasMatch(password);
    final hasUpperAndLower = hasUpper && hasLower;
    final hasNumber = RegExp(r'[0-9]').hasMatch(password);
    final hasSymbol = RegExp(r'[^A-Za-z0-9]').hasMatch(password);

    if (!meetsMin) {
      return PasswordStrengthResult(
        level: PasswordStrengthLevel.weak,
        progress: 0.2,
        meetsMinimumLength: false,
        hasUpperAndLower: hasUpperAndLower,
        hasNumber: hasNumber,
        hasSymbol: hasSymbol,
      );
    }

    int score = 1; // >= 6 chars
    if (hasLongLength) score++;
    if (hasUpperAndLower) score++;
    if (hasNumber) score++;
    if (hasSymbol) score++;

    return switch (score) {
      1 => PasswordStrengthResult(
          level: PasswordStrengthLevel.weak,
          progress: 0.25,
          meetsMinimumLength: true,
          hasUpperAndLower: hasUpperAndLower,
          hasNumber: hasNumber,
          hasSymbol: hasSymbol,
        ),
      2 => PasswordStrengthResult(
          level: PasswordStrengthLevel.fair,
          progress: 0.50,
          meetsMinimumLength: true,
          hasUpperAndLower: hasUpperAndLower,
          hasNumber: hasNumber,
          hasSymbol: hasSymbol,
        ),
      3 => PasswordStrengthResult(
          level: PasswordStrengthLevel.good,
          progress: 0.75,
          meetsMinimumLength: true,
          hasUpperAndLower: hasUpperAndLower,
          hasNumber: hasNumber,
          hasSymbol: hasSymbol,
        ),
      _ => PasswordStrengthResult(
          level: PasswordStrengthLevel.strong,
          progress: 1.0,
          meetsMinimumLength: true,
          hasUpperAndLower: hasUpperAndLower,
          hasNumber: hasNumber,
          hasSymbol: hasSymbol,
        ),
    };
  }
}