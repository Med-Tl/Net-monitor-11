import 'dart:math';
import 'package:dio/dio.dart';
import 'package:flutter/foundation.dart';
import '../models/server_model.dart';
import 'storage_service.dart';

class ApiResponse {
  final List<ServerModel> servers;
  final bool isFromCache;

  ApiResponse({required this.servers, required this.isFromCache});
}

class ApiService {
  late final Dio _dio;
  final StorageService _storageService;
  final Random _random = Random();

  final List<Map<String, dynamic>> _nodes = [
    {'id': '1', 'name': 'DC-TUNIS-01', 'ip': '10.20.1.11', 'lat': '36.80', 'lon': '10.18'},
    {'id': '2', 'name': 'DC-PARIS-02', 'ip': '10.20.2.24', 'lat': '48.85', 'lon': '2.35'},
    {'id': '3', 'name': 'DC-FRANKFURT-03', 'ip': '10.20.3.15', 'lat': '50.11', 'lon': '8.68'},
    {'id': '4', 'name': 'DC-LONDON-04', 'ip': '10.20.4.42', 'lat': '51.50', 'lon': '-0.12'},
    {'id': '5', 'name': 'DC-NEWYORK-05', 'ip': '10.20.5.88', 'lat': '40.71', 'lon': '-74.00'},
  ];

  ApiService(this._storageService) {
    _dio = Dio(
      BaseOptions(
        connectTimeout: const Duration(seconds: 6),
        receiveTimeout: const Duration(seconds: 6),
      ),
    );

    _dio.interceptors.add(
      InterceptorsWrapper(
        onRequest: (options, handler) async {
          final token = await _storageService.getToken();
          if (token != null) {
            options.headers['Authorization'] = 'Bearer $token';
          }
          debugPrint('[DIO REQUEST] ${options.method} ${options.uri}');
          return handler.next(options);
        },
        onResponse: (response, handler) {
          debugPrint('[DIO RESPONSE] ${response.statusCode}');
          return handler.next(response);
        },
        onError: (DioException e, handler) {
          debugPrint('[DIO ERROR] ${e.message}');
          return handler.next(e);
        },
      ),
    );
  }

  Future<ApiResponse> fetchServers({bool forceOffline = false}) async {
    try {
      if (forceOffline) {
        throw DioException(requestOptions: RequestOptions(path: '/v1/forecast'));
      }

      final List<ServerModel> liveServers = [];

      for (final node in _nodes) {
        const host = 'api.' 'open-meteo.com';
        final uri = Uri.https(host, '/v1/forecast', {
          'latitude': node['lat'],
          'longitude': node['lon'],
          'current_weather': 'true',
        });

        final response = await _dio.getUri(uri);
        final current = response.data['current_weather'];
        final double temp = (current['temperature'] as num).toDouble();
        final double wind = (current['windspeed'] as num).toDouble();

        final double cpu = (wind * 2.5 + _random.nextInt(15)).clamp(8.0, 95.0);
        final double ram = (temp * 1.8 + 25 + _random.nextInt(10)).clamp(15.0, 92.0);
        final String status = cpu > 80 ? 'warning' : 'online';

        liveServers.add(
          ServerModel(
            id: node['id'],
            name: node['name'],
            ipAddress: node['ip'],
            status: status,
            cpuUsage: double.parse(cpu.toStringAsFixed(1)),
            ramUsage: double.parse(ram.toStringAsFixed(1)),
            temperature: temp,
          ),
        );
      }

      // Save live data locally in SharedPreferences
      await _storageService.cacheServers(liveServers);
      return ApiResponse(servers: liveServers, isFromCache: false);
    } catch (_) {
      // Load previously saved data from SharedPreferences
      final cachedServers = await _storageService.getCachedServers();
      return ApiResponse(servers: cachedServers, isFromCache: true);
    }
  }
}
