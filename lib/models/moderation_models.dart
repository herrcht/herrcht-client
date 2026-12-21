enum ReportStatus {
  open('OPEN'),
  underReview('UNDER_REVIEW'),
  resolved('RESOLVED'),
  dismissed('DISMISSED');

  final String apiValue;
  const ReportStatus(this.apiValue);

  static ReportStatus fromApi(Object? value) => ReportStatus.values.firstWhere(
    (status) => status.apiValue == value?.toString(),
    orElse: () => ReportStatus.open,
  );
}

enum ReportCategory {
  spam('SPAM'),
  harassment('HARASSMENT'),
  hateSpeech('HATE_SPEECH'),
  cheatingExploit('CHEATING_EXPLOIT'),
  inappropriateName('INAPPROPRIATE_NAME'),
  other('OTHER');

  final String apiValue;
  const ReportCategory(this.apiValue);

  static ReportCategory fromApi(Object? value) =>
      ReportCategory.values.firstWhere(
        (category) => category.apiValue == value?.toString(),
        orElse: () => ReportCategory.other,
      );
}

enum ReportSourceType {
  chatMessage('CHAT_MESSAGE'),
  directMessage('DIRECT_MESSAGE'),
  profile('PROFILE'),
  planet('PLANET'),
  other('OTHER');

  final String apiValue;
  const ReportSourceType(this.apiValue);

  static ReportSourceType fromApi(Object? value) =>
      ReportSourceType.values.firstWhere(
        (source) => source.apiValue == value?.toString(),
        orElse: () => ReportSourceType.other,
      );
}

enum SanctionStatus {
  active('ACTIVE'),
  expired('EXPIRED'),
  revoked('REVOKED');

  final String apiValue;
  const SanctionStatus(this.apiValue);

  static SanctionStatus fromApi(Object? value) =>
      SanctionStatus.values.firstWhere(
        (status) => status.apiValue == value?.toString(),
        orElse: () => SanctionStatus.active,
      );
}

enum SanctionType {
  warning('WARNING'),
  chatMute('CHAT_MUTE'),
  temporaryBan('TEMPORARY_BAN'),
  permanentBan('PERMANENT_BAN');

  final String apiValue;
  const SanctionType(this.apiValue);

  static SanctionType fromApi(Object? value) => SanctionType.values.firstWhere(
    (type) => type.apiValue == value?.toString(),
    orElse: () => SanctionType.warning,
  );
}

class ModerationReport {
  final String id;
  final String reporterUserId;
  final String reporterNickname;
  final String targetUserId;
  final String targetNickname;
  final ReportCategory category;
  final ReportSourceType? sourceType;
  final String? referenceId;
  final String description;
  final ReportStatus status;
  final String? reviewedByUserId;
  final String? reviewedByNickname;
  final String? resolutionNote;
  final String? resultingSanctionId;
  final DateTime createdAt;
  final DateTime? resolvedAt;

  const ModerationReport({
    required this.id,
    required this.reporterUserId,
    required this.reporterNickname,
    required this.targetUserId,
    required this.targetNickname,
    required this.category,
    required this.sourceType,
    this.referenceId,
    required this.description,
    required this.status,
    this.reviewedByUserId,
    this.reviewedByNickname,
    this.resolutionNote,
    this.resultingSanctionId,
    required this.createdAt,
    this.resolvedAt,
  });

  bool get isClosed =>
      status == ReportStatus.resolved || status == ReportStatus.dismissed;

  factory ModerationReport.fromJson(Map<String, dynamic> json) {
    return ModerationReport(
      id: json['id']?.toString() ?? '',
      reporterUserId: json['reporterUserId']?.toString() ?? '',
      reporterNickname: json['reporterNickname']?.toString() ?? '',
      targetUserId: json['targetUserId']?.toString() ?? '',
      targetNickname: json['targetNickname']?.toString() ?? '',
      category: ReportCategory.fromApi(json['category']),
      sourceType: json['sourceType'] == null
          ? null
          : ReportSourceType.fromApi(json['sourceType']),
      referenceId: json['referenceId']?.toString(),
      description: json['description']?.toString() ?? '',
      status: ReportStatus.fromApi(json['status']),
      reviewedByUserId: json['reviewedByUserId']?.toString(),
      reviewedByNickname: json['reviewedByNickname']?.toString(),
      resolutionNote: json['resolutionNote']?.toString(),
      resultingSanctionId: json['resultingSanctionId']?.toString(),
      createdAt:
          DateTime.tryParse(json['createdAt']?.toString() ?? '') ??
          DateTime.fromMillisecondsSinceEpoch(0, isUtc: true),
      resolvedAt: DateTime.tryParse(json['resolvedAt']?.toString() ?? ''),
    );
  }
}

class PlayerSanction {
  final String id;
  final SanctionType type;
  final SanctionStatus status;
  final String reason;
  final String? appealThreadId;
  final DateTime? expiresAt;
  final DateTime? revokedAt;
  final String? revokeReason;
  final DateTime createdAt;

  const PlayerSanction({
    required this.id,
    required this.type,
    required this.status,
    required this.reason,
    this.appealThreadId,
    this.expiresAt,
    this.revokedAt,
    this.revokeReason,
    required this.createdAt,
  });

  factory PlayerSanction.fromJson(Map<String, dynamic> json) {
    return PlayerSanction(
      id: json['id']?.toString() ?? '',
      type: SanctionType.fromApi(json['type']),
      status: SanctionStatus.fromApi(json['status']),
      reason: json['reason']?.toString() ?? '',
      appealThreadId: json['appealThreadId']?.toString(),
      expiresAt: DateTime.tryParse(json['expiresAt']?.toString() ?? ''),
      revokedAt: DateTime.tryParse(json['revokedAt']?.toString() ?? ''),
      revokeReason: json['revokeReason']?.toString(),
      createdAt:
          DateTime.tryParse(json['createdAt']?.toString() ?? '') ??
          DateTime.fromMillisecondsSinceEpoch(0, isUtc: true),
    );
  }
}

class StaffSanction {
  final String id;
  final String targetUserId;
  final String targetNickname;
  final String issuedByUserId;
  final String issuedByNickname;
  final SanctionType type;
  final SanctionStatus status;
  final String reason;
  final String? internalNote;
  final String? reportId;
  final String? appealThreadId;
  final DateTime? expiresAt;
  final String? revokedByUserId;
  final String? revokedByNickname;
  final DateTime? revokedAt;
  final String? revokeReason;
  final DateTime createdAt;

  const StaffSanction({
    required this.id,
    required this.targetUserId,
    required this.targetNickname,
    required this.issuedByUserId,
    required this.issuedByNickname,
    required this.type,
    required this.status,
    required this.reason,
    this.internalNote,
    this.reportId,
    this.appealThreadId,
    this.expiresAt,
    this.revokedByUserId,
    this.revokedByNickname,
    this.revokedAt,
    this.revokeReason,
    required this.createdAt,
  });

  factory StaffSanction.fromJson(Map<String, dynamic> json) {
    return StaffSanction(
      id: json['id']?.toString() ?? '',
      targetUserId: json['targetUserId']?.toString() ?? '',
      targetNickname: json['targetNickname']?.toString() ?? '',
      issuedByUserId: json['issuedByUserId']?.toString() ?? '',
      issuedByNickname: json['issuedByNickname']?.toString() ?? '',
      type: SanctionType.fromApi(json['type']),
      status: SanctionStatus.fromApi(json['status']),
      reason: json['reason']?.toString() ?? '',
      internalNote: json['internalNote']?.toString(),
      reportId: json['reportId']?.toString(),
      appealThreadId: json['appealThreadId']?.toString(),
      expiresAt: DateTime.tryParse(json['expiresAt']?.toString() ?? ''),
      revokedByUserId: json['revokedByUserId']?.toString(),
      revokedByNickname: json['revokedByNickname']?.toString(),
      revokedAt: DateTime.tryParse(json['revokedAt']?.toString() ?? ''),
      revokeReason: json['revokeReason']?.toString(),
      createdAt:
          DateTime.tryParse(json['createdAt']?.toString() ?? '') ??
          DateTime.fromMillisecondsSinceEpoch(0, isUtc: true),
    );
  }
}

typedef ModerationSanction = StaffSanction;
