import 'dart:convert';
import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import 'package:shared_preferences/shared_preferences.dart';
import '../models/server_model.dart';

class StorageService {
  // Atelier 04: Secure storage for sensitive tokens (instead of SharedPreferences)
  final FlutterSecureStorage _secureStorage = const FlutterSecureStorage();
  static const String _tokenKey = 'auth_jwt_token';
  static const String _cacheKey = 'cached_servers_list';

  // Save JWT token securely
  Future<void> saveToken(String token) async {
    await _secureStorage.write(key: _tokenKey, value: token);
  }

  Future<String?> getToken() async {
    return await _secureStorage.read(key: _tokenKey);
  }

  Future<void> clearToken() async {
    await _secureStorage.delete(key: _tokenKey);
  }

  // Group 4 & Atelier 03: Cache servers locally using SharedPreferences
  Future<void> cacheServers(List<ServerModel> servers) async {
    final prefs = await SharedPreferences.getInstance();
    final String encoded = jsonEncode(servers.map((s) => s.toJson()).toList());
    await prefs.setString(_cacheKey, encoded);
  }

  Future<List<ServerModel>> getCachedServers() async {
    final prefs = await SharedPreferences.getInstance();
    final String? cached = prefs.getString(_cacheKey);
    if (cached == null) return [];

    final List<dynamic> decoded = jsonDecode(cached);
    return decoded.map((item) => ServerModel.fromJson(item)).toList();
  }
}
