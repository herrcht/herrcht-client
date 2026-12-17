class EmailActionResponse {
  final String email;
  final bool emailVerified;
  final bool verificationSent;
  final DateTime? expiresAt;
  final DateTime? resendAvailableAt;

  const EmailActionResponse({
    required this.email,
    required this.emailVerified,
    required this.verificationSent,
    this.expiresAt,
    this.resendAvailableAt,
  });

  factory EmailActionResponse.fromJson(Map<String, dynamic> json) {
    return EmailActionResponse(
      email: json['email']?.toString() ?? '',
      emailVerified: json['emailVerified'] == true,
      verificationSent: json['verificationSent'] == true,
      expiresAt: DateTime.tryParse(json['expiresAt']?.toString() ?? ''),
      resendAvailableAt: DateTime.tryParse(
        json['resendAvailableAt']?.toString() ?? '',
      ),
    );
  }
}
