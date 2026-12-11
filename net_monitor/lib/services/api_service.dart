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

  ApiService(this._storageService) {
    _dio = Dio(
      BaseOptions(
        baseUrl: 'https://typicode.com',
        connectTimeout: const Duration(seconds: 5),
        receiveTimeout: const Duration(seconds: 5),
      ),
    );

    // Atelier 03 & 04: Interceptor to log requests/errors without exposing passwords
    _dio.interceptors.add(
      InterceptorsWrapper(
        onRequest: (options, handler) async {
          final token = await _storageService.getToken();
          if (token != null) {
            options.headers['Authorization'] = 'Bearer $token';
          }
          debugPrint('[DIO REQUEST] ${options.method} ${options.path}');
          return handler.next(options);
        },
        onResponse: (response, handler) {
          debugPrint('[DIO RESPONSE] ${response.statusCode} ${response.requestOptions.path}');
          return handler.next(response);
        },
        onError: (DioException e, handler) {
          debugPrint('[DIO ERROR] ${e.message}');
          return handler.next(e);
        },
      ),
    );
  }

  // Fetch servers from REST API, fallback to local cache if offline
  Future<ApiResponse> fetchServers({bool forceOffline = false}) async {
    try {
      if (forceOffline) {
        throw DioException(requestOptions: RequestOptions(path: '/users'));
      }

      final response = await _dio.get('/users');
      final List<dynamic> data = response.data;
      final servers = data.map((json) => ServerModel.fromJson(json)).toList();

      // Update local cache on success
      await _storageService.cacheServers(servers);
      return ApiResponse(servers: servers, isFromCache: false);
    } catch (_) {
      // Atelier 03: Resilience - load from cache when network fails
      final cachedServers = await _storageService.getCachedServers();
      return ApiResponse(servers: cachedServers, isFromCache: true);
    }
  }
}
