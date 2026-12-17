class ServerLinks {
  final String? homepageUrl;
  final String? termsOfServiceUrl;
  final String? codeOfConductUrl;

  const ServerLinks({
    this.homepageUrl,
    this.termsOfServiceUrl,
    this.codeOfConductUrl,
  });

  factory ServerLinks.fromJson(Map<String, dynamic>? json) {
    if (json == null) return const ServerLinks();
    return ServerLinks(
      homepageUrl: json['homepageUrl'] as String?,
      termsOfServiceUrl: json['termsOfServiceUrl'] as String?,
      codeOfConductUrl: json['codeOfConductUrl'] as String?,
    );
  }
}

class ServerDocs {
  final String welcome;
  final String motd;
  final String rules;

  const ServerDocs({
    required this.welcome,
    required this.motd,
    required this.rules,
  });

  factory ServerDocs.fromJson(Map<String, dynamic>? json) {
    if (json == null) {
      return const ServerDocs(welcome: '', motd: '', rules: '');
    }
    return ServerDocs(
      welcome: (json['welcome'] as String?) ?? '',
      motd: (json['motd'] as String?) ?? '',
      rules: (json['rules'] as String?) ?? '',
    );
  }
}

class ServerStatus {
  final String serverName;
  final bool online;
  final bool registrationEnabled;
  final bool mailEnabled;
  final ServerLinks links;
  final ServerDocs docs;
  final int? pingMs;
  final DateTime checkedAt;

  const ServerStatus({
    required this.serverName,
    required this.online,
    required this.registrationEnabled,
    this.mailEnabled = false,
    required this.links,
    required this.docs,
    this.pingMs,
    required this.checkedAt,
  });

  factory ServerStatus.fromJson(Map<String, dynamic> json, {int? pingMs}) {
    return ServerStatus(
      serverName: (json['serverName'] as String?) ?? 'Herrcht Server',
      online: (json['online'] as bool?) ?? true,
      registrationEnabled: (json['registrationEnabled'] as bool?) ?? true,
      mailEnabled: (json['mailEnabled'] as bool?) ?? false,
      links: ServerLinks.fromJson(json['links'] as Map<String, dynamic>?),
      docs: ServerDocs.fromJson(json['docs'] as Map<String, dynamic>?),
      pingMs: pingMs,
      checkedAt: DateTime.now(),
    );
  }
}
