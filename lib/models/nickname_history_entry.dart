class NicknameHistoryEntry {
  final String id;
  final String userId;
  final String oldNickname;
  final String newNickname;
  final bool administrative;
  final DateTime changedAt;
  final DateTime quarantineUntil;

  const NicknameHistoryEntry({
    required this.id,
    required this.userId,
    required this.oldNickname,
    required this.newNickname,
    required this.administrative,
    required this.changedAt,
    required this.quarantineUntil,
  });

  factory NicknameHistoryEntry.fromJson(Map<String, dynamic> json) {
    return NicknameHistoryEntry(
      id: json['id']?.toString() ?? '',
      userId: json['userId']?.toString() ?? '',
      oldNickname: json['oldNickname']?.toString() ?? '',
      newNickname: json['newNickname']?.toString() ?? '',
      administrative: json['administrative'] == true,
      changedAt: DateTime.parse(json['changedAt'].toString()),
      quarantineUntil: DateTime.parse(json['quarantineUntil'].toString()),
    );
  }
}
