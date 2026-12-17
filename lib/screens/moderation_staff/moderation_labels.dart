import '../../l10n/app_localizations.dart';
import '../../models/moderation_models.dart';

String reportStatusLabel(AppLocalizations l10n, ReportStatus status) {
  return switch (status) {
    ReportStatus.open => l10n.reportStatusOpen,
    ReportStatus.underReview => l10n.reportStatusUnderReview,
    ReportStatus.resolved => l10n.reportStatusResolved,
    ReportStatus.dismissed => l10n.reportStatusDismissed,
  };
}

String sanctionTypeLabel(AppLocalizations l10n, SanctionType type) {
  return switch (type) {
    SanctionType.warning => l10n.sanctionTypeWarning,
    SanctionType.chatMute => l10n.sanctionTypeChatMute,
    SanctionType.temporaryBan => l10n.sanctionTypeTemporaryBan,
    SanctionType.permanentBan => l10n.sanctionTypePermanentBan,
  };
}

String sanctionStatusLabel(AppLocalizations l10n, SanctionStatus status) {
  return switch (status) {
    SanctionStatus.active => l10n.sanctionStatusActive,
    SanctionStatus.expired => l10n.sanctionStatusExpired,
    SanctionStatus.revoked => l10n.sanctionStatusRevoked,
  };
}
