enum PasswordStrengthLevel { empty, weak, fair, good, strong }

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
  static const int passwordMinLength = 12;
  static const int passwordMaxLength = 128;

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

  static final RegExp _emailPattern = RegExp(r'^[^\s@]+@[^\s@]+\.[^\s@]+$');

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

  /// E-mail opcional: vazio é válido; se preenchido, exige formato válido.
  static bool isValidOptionalEmail(String raw) {
    final trimmed = raw.trim();
    if (trimmed.isEmpty) return true;
    return _emailPattern.hasMatch(trimmed);
  }

  /// Mirrors the server's ValidPassword rule: 12..128 characters and no
  /// ISO control characters. Composition requirements are intentionally not
  /// added because the server does not enforce them.
  static bool isValidPassword(String password) {
    if (password.length < passwordMinLength ||
        password.length > passwordMaxLength) {
      return false;
    }
    return !password.runes.any(
      (rune) => rune <= 0x1f || (rune >= 0x7f && rune <= 0x9f),
    );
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

    final meetsMin = password.length >= passwordMinLength;
    final hasScorableLength = password.length >= 6;
    final hasLongLength = password.length >= 10;
    final hasUpper = RegExp(r'[A-Z]').hasMatch(password);
    final hasLower = RegExp(r'[a-z]').hasMatch(password);
    final hasUpperAndLower = hasUpper && hasLower;
    final hasNumber = RegExp(r'[0-9]').hasMatch(password);
    final hasSymbol = RegExp(r'[^A-Za-z0-9]').hasMatch(password);

    if (!hasScorableLength) {
      return PasswordStrengthResult(
        level: PasswordStrengthLevel.weak,
        progress: 0.2,
        meetsMinimumLength: meetsMin,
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
        meetsMinimumLength: meetsMin,
        hasUpperAndLower: hasUpperAndLower,
        hasNumber: hasNumber,
        hasSymbol: hasSymbol,
      ),
      2 => PasswordStrengthResult(
        level: PasswordStrengthLevel.fair,
        progress: 0.50,
        meetsMinimumLength: meetsMin,
        hasUpperAndLower: hasUpperAndLower,
        hasNumber: hasNumber,
        hasSymbol: hasSymbol,
      ),
      3 => PasswordStrengthResult(
        level: PasswordStrengthLevel.good,
        progress: 0.75,
        meetsMinimumLength: meetsMin,
        hasUpperAndLower: hasUpperAndLower,
        hasNumber: hasNumber,
        hasSymbol: hasSymbol,
      ),
      _ => PasswordStrengthResult(
        level: PasswordStrengthLevel.strong,
        progress: 1.0,
        meetsMinimumLength: meetsMin,
        hasUpperAndLower: hasUpperAndLower,
        hasNumber: hasNumber,
        hasSymbol: hasSymbol,
      ),
    };
  }

  static const int roleCodeMinLength = 3;
  static const int roleCodeMaxLength = 50;
  static final RegExp roleCodePattern = RegExp(r'^[A-Za-z][A-Za-z0-9_]{2,49}$');

  static bool isValidRoleCode(String raw) {
    final trimmed = raw.trim();
    if (trimmed.length < roleCodeMinLength ||
        trimmed.length > roleCodeMaxLength) {
      return false;
    }
    return roleCodePattern.hasMatch(trimmed);
  }
}