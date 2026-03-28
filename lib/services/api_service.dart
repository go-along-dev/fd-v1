import 'package:dio/dio.dart';
import 'package:supabase_flutter/supabase_flutter.dart';
import 'dart:developer' as dev;
import '../models/user.dart';
import '../models/ride.dart';
import '../models/fare_model.dart';

/// Senior Engineer's Production-Ready API Service
/// Handles all communication between Flutter and FastAPI
class ApiService {
  static final ApiService instance = ApiService._();
  late final Dio _dio;

  // New Production GCP Cloud Run URL
  static const String baseUrl = 'https://goalong-api-393831338683.asia-south1.run.app/api/v1';

  ApiService._() {
    _dio = Dio(BaseOptions(
      baseUrl: baseUrl,
      connectTimeout: const Duration(seconds: 15),
      receiveTimeout: const Duration(seconds: 15),
      headers: {
        'Content-Type': 'application/json',
        'Accept': 'application/json',
      },
    ));

    // Request & Auth Interceptor — PRODUCTION READY
    _dio.interceptors.add(InterceptorsWrapper(
      onRequest: (options, handler) async {
        // 1. EXTRACT JWT FROM SUPABASE
        final session = Supabase.instance.client.auth.currentSession;
        final token = session?.accessToken;

        // 2. VALIDATION: STOP IF TOKEN IS NULL
        if (token == null) {
          dev.log('❌ AUTH_FATAL: No Supabase token found.');
          return handler.reject(DioException(
            requestOptions: options,
            error: 'Authentication Required: No session found. Please login again.',
          ));
        }

        // 3. ATTACH HEADERS
        options.headers['Authorization'] = 'Bearer $token';
        options.headers['Content-Type'] = 'application/json';
        
        // 4. CRITICAL LOGS (For Debugging 401s)
        dev.log('--- 🚀 API CALL START ---');
        dev.log('📍 URL: ${options.uri}');
        dev.log('🔑 TOKEN: $token'); // FULL TOKEN FOR DEBUGGING
        dev.log('📑 HEADERS: ${options.headers}');
        dev.log('-------------------------');
        
        return handler.next(options);
      },
      onResponse: (response, handler) {
        dev.log('✅ API SUCCESS: [${response.statusCode}] ${response.requestOptions.path}');
        return handler.next(response);
      },
      onError: (error, handler) {
        dev.log('⚠️ API ERROR: [${error.response?.statusCode}] ${error.requestOptions.path}');
        dev.log('💬 SERVER RESPONSE: ${error.response?.data}');
        
        final apiError = _handleError(error);
        return handler.next(DioException(
          requestOptions: error.requestOptions,
          error: apiError,
          response: error.response,
        ));
      },
    ));
  }

  /// Specialized endpoint for fetching rides
  Future<List<RideModel>> getRides({Map<String, dynamic>? filters}) async {
    try {
      final response = await _dio.get('/rides', queryParameters: filters);
      final List list = response.data['data'] ?? response.data;
      return list.map((r) => RideModel.fromJson(r)).toList();
    } on DioException catch (e) {
      throw _handleError(e);
    }
  }

  /// Syncs Supabase Auth user with FastAPI Database
  Future<UserModel> syncUser({required String name, required String phone, required String role}) async {
    try {
      // Keys MUST match FastAPI AuthSyncRequest schema exactly
      final response = await _dio.post('/auth/sync', data: {
        'name': name,     // matches 'name' in backend
        'phone': phone,   // matches 'phone' in backend
        'role': role,     // matches 'role' in backend (SyncRequest extension)
      });
      final userData = response.data['data'] ?? response.data;
      return UserModel.fromJson(userData);
    } on DioException catch (e) {
      throw _handleError(e);
    }
  }

  /// Calculates fare estimate based on coordinates and seats
  Future<FareModel> calculateFare({
    required double srcLat,
    required double srcLng,
    required double dstLat,
    required double dstLng,
    required int seats,
    double mileageKmpl = 15.0,
  }) async {
    try {
      final response = await _dio.get('/fare/calculate', queryParameters: {
        'source_lat': srcLat,
        'source_lng': srcLng,
        'dest_lat': dstLat,
        'dest_lng': dstLng,
        'seats': seats,
        'mileage_kmpl': mileageKmpl,
      });
      return FareModel.fromJson(response.data);
    } on DioException catch (e) {
      throw _handleError(e);
    }
  }

  /// GENERIC CLIENT METHODS
  Future<Response> get(String path, {Map<String, dynamic>? params}) => _dio.get(path, queryParameters: params);
  Future<Response> post(String path, {dynamic data}) => _dio.post(path, data: data);
  Future<Response> delete(String path, {dynamic data}) => _dio.delete(path, data: data);
  Future<Response> put(String path, {dynamic data}) => _dio.put(path, data: data);

  /// Fetches profile of the currently logged-in user
  Future<UserModel> getCurrentUser() async {
    try {
      final response = await _dio.get('/users/me');
      final userData = response.data['data'] ?? response.data;
      return UserModel.fromJson(userData);
    } on DioException catch (e) {
      throw _handleError(e);
    }
  }

  /// Centralized Error Handling
  String _handleError(DioException e) {
    if (e.response != null) {
      final detail = e.response?.data?['detail'];
      if (detail != null) return detail.toString();
      return 'API Error ${e.response?.statusCode}';
    }
    return e.message ?? 'Unknown network error';
  }
}
