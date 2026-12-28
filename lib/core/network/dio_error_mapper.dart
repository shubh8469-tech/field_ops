import 'package:dio/dio.dart';
import 'package:field_ops/core/error/failure.dart';

final class DioErrorMapper {
  static Failure map(Object error) {
    if (error is! DioException) {
      return NetworkFailure(
        message: 'An unexpected error occurred.',
        code: 'UNKNOWN',
      );
    }
    return switch (error.type) {
      DioExceptionType.connectionTimeout ||
      DioExceptionType.sendTimeout ||
      DioExceptionType.receiveTimeout => const NetworkFailure(
        message: 'Request timed out. Please check your connection and retry.',
        code: 'TIMEOUT',
      ),
      DioExceptionType.connectionError => const NetworkFailure(
        message: 'No internet connection. Changes will be saved offline.',
        code: 'NO_INTERNET',
      ),
      DioExceptionType.cancel => const NetworkFailure(
        message: 'Request was cancelled.',
        code: 'CANCELLED',
      ),
      DioExceptionType.badCertificate => const NetworkFailure(
        message: 'Secure connection failed (invalid certificate).',
        code: 'BAD_CERTIFICATE',
      ),
      DioExceptionType.badResponse => _mapStatusCode(error.response),
      DioExceptionType.unknown => const NetworkFailure(
        message: 'Network error occurred. Please try again.',
        code: 'UNKNOWN',
      ),
      // TODO: Handle this case.
      DioExceptionType.transformTimeout => throw UnimplementedError(),
    };
  }

  static Failure _mapStatusCode(Response<dynamic>? response) {
    final statusCode = response?.statusCode;
    final serverMessage = _extractServerMessage(response?.data);

    return switch (statusCode) {
      400 => NetworkFailure(
        message: serverMessage ?? 'Invalid request. Please check your input.',
        code: 'HTTP_400',
      ),
      401 => AuthFailure(
        message: serverMessage ?? 'Session expired. Please sign in again.',
        code: 'HTTP_401',
      ),
      403 => AuthFailure(
        message: serverMessage ?? 'You do not have permission for this action.',
        code: 'HTTP_403',
      ),
      404 => NetworkFailure(
        message: serverMessage ?? 'Requested resource was not found.',
        code: 'HTTP_404',
      ),
      409 => NetworkFailure(
        message: serverMessage ?? 'Conflict detected. Please refresh and retry.',
        code: 'HTTP_409',
      ),
      422 => NetworkFailure(
        message: serverMessage ?? 'Validation failed. Please review the details.',
        code: 'HTTP_422',
      ),
      500 || 502 || 503 || 504 => NetworkFailure(
        message: serverMessage ?? 'Server is temporarily unavailable.',
        code: 'HTTP_${statusCode ?? 500}',
      ),
      _ => NetworkFailure(
        message: serverMessage ?? 'Request failed ($statusCode).',
        code: 'HTTP_${statusCode ?? 'UNKNOWN'}',
      ),
    };
  }

  static String? _extractServerMessage(dynamic data) {
    if (data is Map<String, dynamic>) {
      final msg = data['message'] ?? data['error'];
      if (msg is String && msg.trim().isNotEmpty) {
        return msg.trim();
      }
    }
    return null;
  }
}

