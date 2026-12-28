import 'package:field_ops/core/error/failure.dart';

sealed class ApiResponse<T>{

  bool get isSuccess => this is ApiSuccess<T>;

  bool get isFailure => this is ApiFailure<T>;
}

final class ApiSuccess<T> extends ApiResponse<T>{
  final T data;
  final int? statusCode;

  ApiSuccess({required this.data, required this.statusCode});
}

final class ApiFailure<T> extends ApiResponse<T>{
  final Failure failure;

  ApiFailure({required this.failure});
}