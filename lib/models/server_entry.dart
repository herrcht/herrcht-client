class ServerEntry {
  final String id;
  final String baseUrl;
  final String? cachedName;
  final String? authToken;
  final String? lastLoginEmail;

  const ServerEntry({
    required this.id,
    required this.baseUrl,
    this.cachedName,
    this.authToken,
    this.lastLoginEmail,
  });

  bool get isAuthenticated => authToken != null && authToken!.isNotEmpty;

  ServerEntry copyWith({
    String? cachedName,
    String? authToken,
    String? lastLoginEmail,
    bool clearAuthToken = false,
  }) {
    return ServerEntry(
      id: id,
      baseUrl: baseUrl,
      cachedName: cachedName ?? this.cachedName,
      authToken: clearAuthToken ? null : (authToken ?? this.authToken),
      lastLoginEmail: lastLoginEmail ?? this.lastLoginEmail,
    );
  }

  Map<String, dynamic> toJson() => {
        'id': id,
        'baseUrl': baseUrl,
        'cachedName': cachedName,
        'authToken': authToken,
        'lastLoginEmail': lastLoginEmail,
      };

  factory ServerEntry.fromJson(Map<String, dynamic> json) => ServerEntry(
        id: json['id'] as String,
        baseUrl: json['baseUrl'] as String,
        cachedName: json['cachedName'] as String?,
        authToken: json['authToken'] as String?,
        lastLoginEmail: json['lastLoginEmail'] as String?,
      );
}