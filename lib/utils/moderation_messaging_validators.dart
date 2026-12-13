import '../models/moderation_models.dart';

class ModerationMessagingValidators {
  // Limites padrão alinhados com os DTOs e validators do servidor
  static const int defaultSubjectMaxLength = 140;
  static const int defaultBodyMaxLength = 4000;
  static const int defaultChatMessageMaxLength = 500;

  static const int reportDescriptionMinLength = 10;
  static const int reportDescriptionMaxLength = 2000;

  static const int sanctionReasonMinLength = 5;
  static const int sanctionReasonMaxLength = 1000;
  static const int sanctionInternalNoteMaxLength = 1000;
  static const int maxSanctionDurationMinutes = 525600; // 365 dias

  static const int revokeReasonMinLength = 5;
  static const int revokeReasonMaxLength = 500;

  static const int reviewResolutionNoteMaxLength = 1000;
  static const int targetRoleCodeMaxLength = 50;

  static final RegExp targetRoleCodePattern = RegExp(r'^[A-Za-z0-9_]*$');

  static bool isValidTargetNickname(String raw) {
    final trimmed = raw.trim();
    return trimmed.isNotEmpty && trimmed.length <= 50;
  }

  static bool isValidSubject(
    String raw, {
    int maxLength = defaultSubjectMaxLength,
  }) {
    final trimmed = raw.trim();
    return trimmed.isNotEmpty && trimmed.length <= maxLength;
  }

  static bool isValidBody(String raw, {int maxLength = defaultBodyMaxLength}) {
    final trimmed = raw.trim();
    return trimmed.isNotEmpty && trimmed.length <= maxLength;
  }

  static bool isValidChatMessage(
    String raw, {
    int maxLength = defaultChatMessageMaxLength,
  }) {
    final trimmed = raw.trim();
    return trimmed.isNotEmpty && trimmed.length <= maxLength;
  }

  static bool isValidReportDescription(String raw) {
    final trimmed = raw.trim();
    return trimmed.length >= reportDescriptionMinLength &&
        trimmed.length <= reportDescriptionMaxLength;
  }

  static bool isValidSanctionReason(String raw) {
    final trimmed = raw.trim();
    return trimmed.length >= sanctionReasonMinLength &&
        trimmed.length <= sanctionReasonMaxLength;
  }

  static bool isValidSanctionInternalNote(String? raw) {
    if (raw == null || raw.trim().isEmpty) return true;
    return raw.trim().length <= sanctionInternalNoteMaxLength;
  }

  static bool requiresDuration(SanctionType type) {
    return type == SanctionType.chatMute || type == SanctionType.temporaryBan;
  }

  static bool isValidSanctionDuration(SanctionType type, int? durationMinutes) {
    if (requiresDuration(type)) {
      return durationMinutes != null &&
          durationMinutes > 0 &&
          durationMinutes <= maxSanctionDurationMinutes;
    }
    return durationMinutes == null;
  }

  static bool isValidRevokeReason(String raw) {
    final trimmed = raw.trim();
    return trimmed.length >= revokeReasonMinLength &&
        trimmed.length <= revokeReasonMaxLength;
  }

  static bool isValidResolutionNote(String? raw) {
    if (raw == null || raw.trim().isEmpty) return true;
    return raw.trim().length <= reviewResolutionNoteMaxLength;
  }

  static bool isValidBroadcastTargetRoleCode(String? raw) {
    if (raw == null || raw.trim().isEmpty) return true;
    final trimmed = raw.trim();
    return trimmed.length <= targetRoleCodeMaxLength &&
        targetRoleCodePattern.hasMatch(trimmed);
  }
}
