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
  // Espelha NamingRules.java do herrcht-server:
  // 3..32 chars, inicia e termina com [a-zA-Z0-9], permite espaço simples, '-', '_', '\'' no meio
  static final RegExp _nicknamePattern = RegExp(
    r"^[A-Za-z0-9](?:[A-Za-z0-9_-]|[' ][A-Za-z0-9_-]){1,30}[A-Za-z0-9]$",
  );

  // Espelha ColonyNameRules.java do herrcht-server: 2..40 chars
  static final RegExp _colonyNamePattern = RegExp(
    r"^[A-Za-z0-9](?:[A-Za-z0-9_-]|[' ][A-Za-z0-9_-]){0,38}[A-Za-z0-9]$",
  );

  static final RegExp _emailPattern = RegExp(
    r'^[^\s@]+@[^\s@]+\.[^\s@]+$',
  );

  static bool isValidNickname(String raw) {
    final trimmed = raw.trim();
    if (trimmed.length < 3 || trimmed.length > 32) return false;
    return _nicknamePattern.hasMatch(trimmed);
  }

  static bool isValidColonyName(String raw) {
    final trimmed = raw.trim();
    if (trimmed.length < 2 || trimmed.length > 40) return false;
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