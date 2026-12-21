class ServerEntry {
  final String id;
  final String baseUrl;
  final String? cachedName;
  final String? authToken;
  final String? lastLoginNickname;
  final String? lastLoginEmail;

  const ServerEntry({
    required this.id,
    required this.baseUrl,
    this.cachedName,
    this.authToken,
    this.lastLoginNickname,
    this.lastLoginEmail,
  });

  bool get isAuthenticated => authToken != null && authToken!.isNotEmpty;

  ServerEntry copyWith({
    String? cachedName,
    String? authToken,
    String? lastLoginNickname,
    String? lastLoginEmail,
    bool clearAuthToken = false,
  }) {
    return ServerEntry(
      id: id,
      baseUrl: baseUrl,
      cachedName: cachedName ?? this.cachedName,
      authToken: clearAuthToken ? null : (authToken ?? this.authToken),
      lastLoginNickname: lastLoginNickname ?? this.lastLoginNickname,
      lastLoginEmail: lastLoginEmail ?? this.lastLoginEmail,
    );
  }

  Map<String, dynamic> toJson() => {
        'id': id,
        'baseUrl': baseUrl,
        'cachedName': cachedName,
        'authToken': authToken,
        'lastLoginNickname': lastLoginNickname,
        'lastLoginEmail': lastLoginEmail,
      };

  factory ServerEntry.fromJson(Map<String, dynamic> json) => ServerEntry(
        id: json['id'] as String,
        baseUrl: json['baseUrl'] as String,
        cachedName: json['cachedName'] as String?,
        authToken: json['authToken'] as String?,
        lastLoginNickname: json['lastLoginNickname'] as String?,
        lastLoginEmail: json['lastLoginEmail'] as String?,
      );
}