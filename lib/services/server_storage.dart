import 'dart:convert';
import 'package:shared_preferences/shared_preferences.dart';
import '../models/server_entry.dart';

class GlobalIdentityDefaults {
  final String nickname;
  final String email;

  const GlobalIdentityDefaults({
    this.nickname = '',
    this.email = '',
  });
}

class ServerStorage {
  static const _storageKey = 'herrcht.servers.v1';
  static const _globalNicknameKey = 'herrcht.identity.last_nickname.v1';
  static const _globalEmailKey = 'herrcht.identity.last_email.v1';

  Future<List<ServerEntry>> loadServers() async {
    final prefs = await SharedPreferences.getInstance();
    final raw = prefs.getString(_storageKey);
    if (raw == null || raw.isEmpty) return [];

    final list = jsonDecode(raw) as List<dynamic>;
    return list
        .map((item) => ServerEntry.fromJson(item as Map<String, dynamic>))
        .toList();
  }

  Future<void> saveServers(List<ServerEntry> servers) async {
    final prefs = await SharedPreferences.getInstance();
    final encoded = jsonEncode(servers.map((s) => s.toJson()).toList());
    await prefs.setString(_storageKey, encoded);
  }

  Future<void> upsertServer(ServerEntry entry) async {
    final servers = await loadServers();
    final index = servers.indexWhere((s) => s.id == entry.id);
    if (index >= 0) {
      servers[index] = entry;
    } else {
      servers.add(entry);
    }
    await saveServers(servers);
  }

  Future<void> removeServer(String id) async {
    final servers = await loadServers();
    servers.removeWhere((s) => s.id == id);
    await saveServers(servers);
  }

  Future<GlobalIdentityDefaults> loadGlobalIdentityDefaults() async {
    final prefs = await SharedPreferences.getInstance();
    return GlobalIdentityDefaults(
      nickname: prefs.getString(_globalNicknameKey) ?? '',
      email: prefs.getString(_globalEmailKey) ?? '',
    );
  }

  Future<void> saveGlobalIdentityDefaults({
    required String nickname,
    required String email,
  }) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString(_globalNicknameKey, nickname.trim());
    await prefs.setString(_globalEmailKey, email.trim());
  }
}