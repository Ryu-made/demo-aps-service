import 'package:dio/dio.dart';
import 'package:flutter/foundation.dart';

class ApiException implements Exception {
  final int statusCode;
  final String message;

  const ApiException({required this.statusCode, required this.message});

  factory ApiException.fromDioException(DioException e) {
    final statusCode = e.response?.statusCode ?? 0;
    final message = switch (e.type) {
      DioExceptionType.connectionTimeout => '연결 시간이 초과됐습니다.',
      DioExceptionType.receiveTimeout => '응답 시간이 초과됐습니다.',
      DioExceptionType.badResponse =>
        e.response?.data?['message'] as String? ??
            e.response?.statusMessage ??
            '서버 오류가 발생했습니다.',
      DioExceptionType.connectionError => '네트워크 연결을 확인해주세요.',
      _ => e.message ?? '알 수 없는 오류가 발생했습니다.',
    };
    debugPrint('debug error message: $message');
    var exc = ApiException(statusCode: statusCode, message: message);
    return exc;
  }

  @override
  String toString() => 'ApiException($statusCode): $message';
}
