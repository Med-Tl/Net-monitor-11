import 'package:flutter/material.dart';
import '../models/server_model.dart';
import '../services/api_service.dart';
import '../services/storage_service.dart';

// Atelier 02: Explicit authentication states
enum AuthState { unauthenticated, awaiting2FA, authenticated }

class AppProvider extends ChangeNotifier {
  final StorageService _storageService = StorageService();
  late final ApiService _apiService;

  AuthState _authState = AuthState.unauthenticated;
  String? _userEmail;
  List<ServerModel> _servers = [];
  List<String> _alerts = [
    'High CPU spike detected on SRV-BRET',
    'SSL Certificate expiring in 5 days on SRV-ANTONETTE',
    'Unusual SSH login attempt blocked on SRV-SAMANTHA',
  ];
  bool _isLoading = false;
  bool _isOfflineMode = false;
  bool _simulateNetworkCut = false;

  AppProvider() {
    _apiService = ApiService(_storageService);
  }

  // Getters
  AuthState get authState => _authState;
  String? get userEmail => _userEmail;
  List<ServerModel> get servers => _servers;
  List<String> get alerts => _alerts;
  bool get isLoading => _isLoading;
  bool get isOfflineMode => _isOfflineMode;
  bool get simulateNetworkCut => _simulateNetworkCut;

  // Step 1 of Login: Validate credentials -> Move to 2FA
  void submitCredentials(String email, String password) {
    _userEmail = email;
    _authState = AuthState.awaiting2FA;
    notifyListeners();
  }

  // Step 2 of Login: Validate 2FA PIN -> Store secure token & grant access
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

  // Logout & clear secure storage
  Future<void> logout() async {
    await _storageService.clearToken();
    _authState = AuthState.unauthenticated;
    _userEmail = null;
    notifyListeners();
  }

  // Load servers from API or fallback to local cache
  Future<void> loadServers() async {
    _isLoading = true;
    notifyListeners();

    final response = await _apiService.fetchServers(
      forceOffline: _simulateNetworkCut,
    );
    _servers = response.servers;
    _isOfflineMode = response.isFromCache;

    _isLoading = false;
    notifyListeners();
  }

  // Toggle simulated network cut (Atelier 03 demo feature)
  Future<void> toggleNetworkCut(bool value) async {
    _simulateNetworkCut = value;
    await loadServers();
  }

  // Dismiss an alert (Group 2: Dismissible gesture)
  void dismissAlert(int index) {
    _alerts.removeAt(index);
    notifyListeners();
  }
}
