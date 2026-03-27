import 'package:dio/dio.dart';
import 'package:flutter_secure_storage/flutter_secure_storage.dart';

class ApiClient {
  static final ApiClient instance = ApiClient._();
  late final Dio _dio;
  final _storage = const FlutterSecureStorage();
  String? _token;

  // ⚠️ ACTUAL CLOUD RUN URL
  static const String baseUrl =
      'https://goalong-api-393831338683.asia-south1.run.app/api/v1';

  ApiClient._() {
    _dio = Dio(BaseOptions(
      baseUrl: baseUrl,
      connectTimeout: const Duration(seconds: 15),
      receiveTimeout: const Duration(seconds: 15),
      headers: {'Content-Type': 'application/json'},
    ));

    _dio.interceptors.add(InterceptorsWrapper(
      onRequest: (options, handler) async {
        _token ??= await _storage.read(key: 'token');
        if (_token != null) {
          options.headers['Authorization'] = 'Bearer $_token';
        }
        return handler.next(options);
      },
      onError: (error, handler) {
        if (error.response?.statusCode == 401) {
          _token = null;
          _storage.delete(key: 'token');
        }
        final data = error.response?.data;
        final message = data?['detail'] ?? 'Something went wrong';
        final code = data?['code'] ?? 'UNKNOWN_ERROR';
        
        throw ApiException(
          message: message,
          code: code,
          statusCode: error.response?.statusCode ?? 0,
        );
      },
    ));

    _dio.interceptors.add(LogInterceptor(
      requestBody: true,
      responseBody: true,
      error: true,
    ));
  }

  void setToken(String? token) {
    _token = token;
    if (token != null) {
      _storage.write(key: 'token', value: token);
    } else {
      _storage.delete(key: 'token');
    }
  }

  Future<Response> get(String path,
      {Map<String, dynamic>? params}) =>
      _dio.get(path, queryParameters: params);

  Future<Response> post(String path, {dynamic data}) =>
      _dio.post(path, data: data);

  Future<Response> put(String path, {dynamic data}) =>
      _dio.put(path, data: data);

  Future<Response> delete(String path, {dynamic data}) =>
      _dio.delete(path, data: data);

  Future<Response> postMultipart(
      String path, FormData formData) =>
      _dio.post(path, data: formData);
}

class ApiException implements Exception {
  final String message;
  final String code;
  final int statusCode;

  const ApiException({
    required this.message,
    required this.code,
    required this.statusCode,
  });

  @override
  String toString() => message;
}