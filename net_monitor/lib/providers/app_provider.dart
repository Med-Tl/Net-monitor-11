import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';
import '../models/server_model.dart';
import '../services/api_service.dart';
import '../services/storage_service.dart';

enum AuthState { unauthenticated, awaiting2FA, authenticated }

class AlertRule {
  final String id;
  final String serverId;
  final String serverName;
  final double cpuThreshold;
  final List<String> triggeredLogs;

  AlertRule({
    required this.id,
    required this.serverId,
    required this.serverName,
    required this.cpuThreshold,
    List<String>? triggeredLogs,
  }) : triggeredLogs = triggeredLogs ?? [];

  Map<String, dynamic> toJson() => {
        'id': id,
        'serverId': serverId,
        'serverName': serverName,
        'cpuThreshold': cpuThreshold,
        'triggeredLogs': triggeredLogs,
      };

  factory AlertRule.fromJson(Map<String, dynamic> json) => AlertRule(
        id: json['id'],
        serverId: json['serverId'],
        serverName: json['serverName'],
        cpuThreshold: (json['cpuThreshold'] as num).toDouble(),
        triggeredLogs: List<String>.from(json['triggeredLogs'] ?? []),
      );
}

class AppProvider extends ChangeNotifier {
  final StorageService _storageService = StorageService();
  late final ApiService _apiService;

  static const String _rulesStorageKey = 'custom_alert_rules';

  AuthState _authState = AuthState.unauthenticated;
  String? _userEmail;
  List<ServerModel> _servers = [];
  final List<String> _alerts = [
    'High CPU spike detected on DC-FRANKFURT-03',
    'SSL Certificate expiring in 5 days on DC-PARIS-02',
    'Unusual SSH login attempt blocked on DC-TUNIS-01',
  ];
  List<AlertRule> _alertRules = [];

  bool _isLoading = false;
  bool _isOfflineMode = false;
  bool _simulateNetworkCut = false;

  AppProvider() {
    _apiService = ApiService(_storageService);
    _loadSavedRules();
  }

  AuthState get authState => _authState;
  String? get userEmail => _userEmail;
  List<ServerModel> get servers => _servers;
  List<String> get alerts => _alerts;
  List<AlertRule> get alertRules => _alertRules;
  bool get isLoading => _isLoading;
  bool get isOfflineMode => _isOfflineMode;
  bool get simulateNetworkCut => _simulateNetworkCut;

  List<AlertRule> rulesForServer(String serverId) {
    return _alertRules.where((r) => r.serverId == serverId).toList();
  }

  Future<void> _loadSavedRules() async {
    final prefs = await SharedPreferences.getInstance();
    final raw = prefs.getString(_rulesStorageKey);
    if (raw != null) {
      final List<dynamic> decoded = jsonDecode(raw);
      _alertRules = decoded.map((e) => AlertRule.fromJson(e)).toList();
      notifyListeners();
    }
  }

  Future<void> _saveRules() async {
    final prefs = await SharedPreferences.getInstance();
    final encoded = jsonEncode(_alertRules.map((r) => r.toJson()).toList());
    await prefs.setString(_rulesStorageKey, encoded);
  }

  Future<void> addAlertRule({
    required ServerModel server,
    required double cpuThreshold,
  }) async {
    final rule = AlertRule(
      id: DateTime.now().millisecondsSinceEpoch.toString(),
      serverId: server.id,
      serverName: server.name,
      cpuThreshold: cpuThreshold,
    );
    _alertRules.add(rule);
    _evaluateSingleRule(rule, server);
    await _saveRules();
    notifyListeners();
  }

  Future<void> deleteAlertRule(String ruleId) async {
    _alertRules.removeWhere((r) => r.id == ruleId);
    await _saveRules();
    notifyListeners();
  }

  void _evaluateAllRules() {
    bool changed = false;
    for (final rule in _alertRules) {
      final match = _servers.where((s) => s.id == rule.serverId);
      if (match.isNotEmpty) {
        if (_evaluateSingleRule(rule, match.first)) {
          changed = true;
        }
      }
    }
    if (changed) {
      _saveRules();
    }
  }

  bool _evaluateSingleRule(AlertRule rule, ServerModel server) {
    if (server.cpuUsage >= rule.cpuThreshold) {
      final now = TimeOfDay.now();
      final timeStr =
          '${now.hour.toString().padLeft(2, '0')}:${now.minute.toString().padLeft(2, '0')}';
      final msg =
          '[$timeStr] ALERT: ${server.name} CPU hit ${server.cpuUsage}% (limit: ${rule.cpuThreshold.toInt()}%)';
      if (rule.triggeredLogs.isEmpty ||
          !rule.triggeredLogs.first.contains('${server.cpuUsage}%')) {
        rule.triggeredLogs.insert(0, msg);
        _alerts.insert(0, msg);
        return true;
      }
    }
    return false;
  }

  void submitCredentials(String email, String password) {
    _userEmail = email;
    _authState = AuthState.awaiting2FA;
    notifyListeners();
  }

  Future<bool> verify2FA(String pin) async {
    if (pin == '1234') {
      await _storageService.saveToken('jwt_secure_token_2026');
      _authState = AuthState.authenticated;
      notifyListeners();
      await loadServers();
      return true;
    }
    return false;
  }

  Future<void> logout() async {
    await _storageService.clearToken();
    _authState = AuthState.unauthenticated;
    _userEmail = null;
    notifyListeners();
  }

  Future<void> loadServers({bool silent = false}) async {
    if (_isLoading) return;
    if (!silent) {
      _isLoading = true;
      notifyListeners();
    }

    final response = await _apiService.fetchServers(
      forceOffline: _simulateNetworkCut,
    );
    _servers = response.servers;
    _isOfflineMode = response.isFromCache;

    _evaluateAllRules();

    _isLoading = false;
    notifyListeners();
  }

  Future<void> toggleNetworkCut(bool value) async {
    _simulateNetworkCut = value;
    await loadServers();
  }

  void dismissAlert(int index) {
    _alerts.removeAt(index);
    notifyListeners();
  }
}
