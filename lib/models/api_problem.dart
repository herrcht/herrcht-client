import 'dart:convert';

class ApiProblem implements Exception {
  final int status;
  final String title;
  final String detail;
  final String? code;
  final Map<String, String> fieldErrors;

  const ApiProblem({
    required this.status,
    required this.title,
    required this.detail,
    this.code,
    this.fieldErrors = const {},
  });

  String get displayMessage {
    final displayCode = code?.trim().isNotEmpty == true
        ? code!.trim()
        : 'UNKNOWN_ERROR';
    final displayDetail = detail.trim().isNotEmpty ? detail.trim() : title;
    return 'HTTP $status - $displayCode - $displayDetail';
  }

  factory ApiProblem.fromResponseBody(int statusCode, String body) {
    try {
      final decoded = jsonDecode(body);
      if (decoded is Map<String, dynamic>) {
        return ApiProblem(
          status: (decoded['status'] as num?)?.toInt() ?? statusCode,
          title: (decoded['title'] as String?) ?? 'HTTP Error $statusCode',
          detail:
              (decoded['detail'] as String?) ??
              'Unexpected error communicating with server.',
          code: decoded['code'] as String?,
          fieldErrors: _parseFieldErrors(decoded['errors']),
        );
      }
    } catch (_) {
      // Fallback caso a resposta não seja JSON RFC 9457
    }
    return ApiProblem(
      status: statusCode,
      title: 'HTTP Error $statusCode',
      detail: 'Server returned status code $statusCode.',
    );
  }

  static Map<String, String> _parseFieldErrors(Object? value) {
    if (value is! Map) return const {};
    return Map.unmodifiable({
      for (final entry in value.entries)
        if (entry.key is String && entry.value != null)
          entry.key as String: entry.value.toString(),
    });
  }

  @override
  String toString() => displayMessage;
}
