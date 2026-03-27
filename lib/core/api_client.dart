import 'package:dio/dio.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

class ApiClient {
  static final ApiClient instance = ApiClient._();
  late final Dio _dio;

  static const String baseUrl =
      'https://goalong-api-pbmdnyohaq-el.a.run.app/api/v1';

  ApiClient._() {
    _dio = Dio(BaseOptions(
      baseUrl: baseUrl,
      connectTimeout: const Duration(seconds: 15),
      receiveTimeout: const Duration(seconds: 15),
      headers: {'Content-Type': 'application/json'},
    ));

    _dio.interceptors.add(InterceptorsWrapper(
      onRequest: (options, handler) async {
        final token = Supabase.instance.client
            .auth.currentSession?.accessToken;
        if (token != null) {
          options.headers['Authorization'] =
              'Bearer $token';
        }
        handler.next(options);
      },
      onError: (error, handler) async {
        if (error.response?.statusCode == 401) {
          try {
            await Supabase.instance.client.auth
                .refreshSession();
            final newToken = Supabase.instance.client
                .auth.currentSession?.accessToken;
            if (newToken != null) {
              error.requestOptions.headers[
                  'Authorization'] =
                  'Bearer $newToken';
              final retry = await _dio
                  .fetch(error.requestOptions);
              handler.resolve(retry);
              return;
            }
          } catch (_) {}
        }
        final data = error.response?.data;
        handler.reject(DioException(
          requestOptions: error.requestOptions,
          error: ApiException(
            message: data?['detail'] ??
                'Something went wrong',
            code: data?['code'] ?? 'UNKNOWN_ERROR',
            statusCode:
                error.response?.statusCode ?? 0,
          ),
          response: error.response,
        ));
      },
    ));
  }

  Future<Response> get(String path,
      {Map<String, dynamic>? params}) =>
      _dio.get(path, queryParameters: params);

  Future<Response> post(String path,
      {dynamic data}) =>
      _dio.post(path, data: data);

  Future<Response> put(String path,
      {dynamic data}) =>
      _dio.put(path, data: data);

  Future<Response> delete(String path,
      {dynamic data}) =>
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
}