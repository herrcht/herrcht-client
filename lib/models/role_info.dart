import 'user_profile.dart';

class RoleInfo {
  static const Set<String> consolidatedSystemPermissions = {
    'ROLE_ADMIN',
    'ROLE_PLAYER',
    'ROLE_MODERATOR',
  };

  final String id;
  final String code;
  final String name;
  final String? description;
  final bool system;
  final int priority;
  final List<String> permissions;
  final DateTime? createdAt;
  final DateTime? updatedAt;

  const RoleInfo({
    required this.id,
    required this.code,
    required this.name,
    this.description,
    required this.system,
    required this.priority,
    required this.permissions,
    this.createdAt,
    this.updatedAt,
  });

  bool get isImmutable {
    final normalizedCode = code.trim().toUpperCase();
    return system ||
        const {
          'ADMIN',
          'MODERATOR',
          'PLAYER',
          'ROLE_ADMIN',
          'ROLE_MODERATOR',
          'ROLE_PLAYER',
        }.contains(normalizedCode);
  }

  List<String> get assignablePermissions => permissions
      .where((p) => !consolidatedSystemPermissions.contains(p))
      .toList();

  factory RoleInfo.fromJson(Map<String, dynamic> json) {
    final rawPermissions = json['permissions'];
    final rawPerms = rawPermissions is List
        ? rawPermissions.map((e) => e.toString()).toList()
        : const <String>[];

    return RoleInfo(
      id: json['id']?.toString() ?? '',
      code: json['code']?.toString() ?? '',
      name: json['name']?.toString() ?? '',
      description: json['description']?.toString(),
      system: json['system'] == true,
      priority: (json['priority'] as num?)?.toInt() ?? 10,
      permissions: rawPerms,
      createdAt: json['createdAt'] != null
          ? DateTime.tryParse(json['createdAt'].toString())
          : null,
      updatedAt: json['updatedAt'] != null
          ? DateTime.tryParse(json['updatedAt'].toString())
          : null,
    );
  }
}

class PaginatedUsersResult {
  final List<UserProfile> content;
  final int totalElements;
  final int totalPages;
  final int number;
  final int size;
  final bool first;
  final bool last;

  const PaginatedUsersResult({
    required this.content,
    required this.totalElements,
    required this.totalPages,
    required this.number,
    required this.size,
    required this.first,
    required this.last,
  });

  factory PaginatedUsersResult.fromJson(Map<String, dynamic> json) {
    final rawList = json['content'] as List<dynamic>? ?? const [];
    return PaginatedUsersResult(
      content: rawList
          .whereType<Map<String, dynamic>>()
          .map(UserProfile.fromJson)
          .toList(),
      totalElements: (json['totalElements'] as num?)?.toInt() ?? rawList.length,
      totalPages: (json['totalPages'] as num?)?.toInt() ?? 1,
      number: (json['number'] as num?)?.toInt() ?? 0,
      size: (json['size'] as num?)?.toInt() ?? 20,
      first: json['first'] == true,
      last: json['last'] != false,
    );
  }
}
