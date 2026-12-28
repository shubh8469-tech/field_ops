import 'package:dio/dio.dart';
import 'package:flutter/foundation.dart';

import 'api_response.dart';
import 'dio_error_mapper.dart';

class DioClient {
  DioClient({required String baseUrl})
      : _dio = Dio(
    BaseOptions(
      baseUrl: baseUrl,
      connectTimeout: const Duration(seconds: 15),
      receiveTimeout: const Duration(seconds: 15),
    ),
  ) {
    if (kDebugMode) {
      _dio.interceptors.add(
        LogInterceptor(requestBody: true, responseBody: true),
      );
    }
  }

  final Dio _dio;

  Future<ApiResponse<T>> get<T>(
      String path, {
        required T Function(dynamic data) parser,
      }) async {
    try {
      final response = await _dio.get<dynamic>(path);
      return ApiSuccess<T>(
        data: parser(response.data),
        statusCode: response.statusCode,
      );
    } catch (e) {
      return ApiFailure<T>(failure: DioErrorMapper.map(e));
    }
  }

  Future<ApiResponse<T>> post<T>(
      String path, {
        Object? data,
        required T Function(dynamic data) parser,
      }) async {
    try {
      final response = await _dio.post<dynamic>(path, data: data);
      return ApiSuccess<T>(
        data: parser(response.data),
        statusCode: response.statusCode,
      );
    } catch (e) {
      return ApiFailure<T>(failure: DioErrorMapper.map(e));
    }
  }

  Future<ApiResponse<T>> uploadMultipart<T>(
      String path, {
        required FormData formData,
        required T Function(dynamic data) parser,
      }) async {
    try {
      final response = await _dio.post<dynamic>(path, data: formData);
      return ApiSuccess<T>(
        data: parser(response.data),
        statusCode: response.statusCode,
      );
    } catch (e) {
      return ApiFailure<T>(failure: DioErrorMapper.map(e));
    }
  }
}