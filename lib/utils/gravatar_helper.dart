import 'dart:convert';
import 'package:crypto/crypto.dart';

class GravatarHelper {
  static String sha256Email(String email) {
    final normalized = email.trim().toLowerCase();
    final bytes = utf8.encode(normalized);
    return sha256.convert(bytes).toString();
  }

  /// Gera a URL da Avatar API do Gravatar usando SHA-256.
  /// Usa `d=404` por padrão para permitir fallback local limpo quando não há avatar.
  static String avatarUrl(
    String email, {
    int size = 128,
    String defaultMode = '404',
  }) {
    final hash = sha256Email(email);
    return 'https://0.gravatar.com/avatar/$hash?s=$size&d=$defaultMode';
  }
}