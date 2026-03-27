import 'package:dio/dio.dart';

class ApiException implements Exception {
  final String message;
  final String code;

  const ApiException({
    required this.message,
    required this.code,
  });

  static ApiException fromDioError(DioException e) {
    final data = e.response?.data;
    return ApiException(
      message: (data is Map && data['detail'] != null) ? data['detail'] : 'Something went wrong',
      code: (data is Map && data['code'] != null) ? data['code'] : 'UNKNOWN_ERROR',
    );
  }
}
