class UserProfile {
  final String id;
  final String nickname;
  final String email;
  final DateTime createdAt;

  const UserProfile({
    required this.id,
    required this.nickname,
    required this.email,
    required this.createdAt,
  });

  factory UserProfile.fromJson(Map<String, dynamic> json) {
    return UserProfile(
      id: json['id'] as String,
      nickname: json['nickname'] as String,
      email: json['email'] as String,
      createdAt: DateTime.parse(json['createdAt'] as String),
    );
  }
}