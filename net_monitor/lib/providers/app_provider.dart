import 'dart:async';
import 'package:flutter/material.dart';
import '../models/server_model.dart';
import '../services/api_service.dart';
import '../services/storage_service.dart';

enum AuthState { unauthenticated, awaiting2FA, authenticated }

class AppProvider extends ChangeNotifier {
  final StorageService _storageService = StorageService();
  late final ApiService _apiService;
  Timer? _liveTimer;

  AuthState _authState = AuthState.unauthenticated;
  String? _userEmail;
  List<ServerModel> _servers = [];
  final List<String> _alerts = [
    'High CPU spike detected on DC-FRANKFURT-03',
    'SSL Certificate expiring in 5 days on DC-PARIS-02',
    'Unusual SSH login attempt blocked on DC-TUNIS-01',
  ];
  bool _isLoading = false;
  bool _isOfflineMode = false;
  bool _simulateNetworkCut = false;

  AppProvider() {
    _apiService = ApiService(_storageService);
  }

  AuthState get authState => _authState;
  String? get userEmail => _userEmail;
  List<ServerModel> get servers => _servers;
  List<String> get alerts => _alerts;
  bool get isLoading => _isLoading;
  bool get isOfflineMode => _isOfflineMode;
  bool get simulateNetworkCut => _simulateNetworkCut;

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
      _startLiveUpdates();
      return true;
    }
    return false;
  }

  void _startLiveUpdates() {
    _liveTimer?.cancel();
    _liveTimer = Timer.periodic(const Duration(seconds: 8), (_) {
      if (_authState == AuthState.authenticated && !_simulateNetworkCut) {
        loadServers(silent: true);
      }
    });
  }

  Future<void> logout() async {
    _liveTimer?.cancel();
    await _storageService.clearToken();
    _authState = AuthState.unauthenticated;
    _userEmail = null;
    notifyListeners();
  }

  Future<void> loadServers({bool silent = false}) async {
    if (!silent) {
      _isLoading = true;
      notifyListeners();
    }

    final response = await _apiService.fetchServers(
      forceOffline: _simulateNetworkCut,
    );
    _servers = response.servers;
    _isOfflineMode = response.isFromCache;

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

  @override
  void dispose() {
    _liveTimer?.cancel();
    super.dispose();
  }
}
