class SessionInfo {
  final String sessionId;
  final DateTime creationTime;
  final DateTime lastAccessedTime;
  final int maxInactiveIntervalSeconds;
  final bool current;

  const SessionInfo({
    required this.sessionId,
    required this.creationTime,
    required this.lastAccessedTime,
    required this.maxInactiveIntervalSeconds,
    required this.current,
  });

  DateTime get expiresAt =>
      lastAccessedTime.add(Duration(seconds: maxInactiveIntervalSeconds));

  factory SessionInfo.fromJson(Map<String, dynamic> json) {
    return SessionInfo(
      sessionId: json['sessionId']?.toString() ?? '',
      creationTime:
          DateTime.tryParse(json['creationTime']?.toString() ?? '') ??
          DateTime.now().toUtc(),
      lastAccessedTime:
          DateTime.tryParse(json['lastAccessedTime']?.toString() ?? '') ??
          DateTime.now().toUtc(),
      maxInactiveIntervalSeconds:
          (json['maxInactiveIntervalSeconds'] as num?)?.toInt() ?? 0,
      current: json['current'] == true,
    );
  }
}

class RevokedSessionsResult {
  final int revokedCount;

  const RevokedSessionsResult({required this.revokedCount});

  factory RevokedSessionsResult.fromJson(Map<String, dynamic> json) {
    return RevokedSessionsResult(
      revokedCount: (json['revokedCount'] as num?)?.toInt() ?? 0,
    );
  }
}
