import 'package:equatable/equatable.dart';

class Failure extends Equatable {

  final String message;
  final String? code;

  const Failure({required this.message, required this.code});

  @override
  List<Object?> get props => [message, code];
}

final class DatabaseFailure extends Failure{
  const DatabaseFailure({required super.message, super.code});
}

final class SecurityFailure extends Failure {
  const SecurityFailure({required super.message, super.code});
}

final class NetworkFailure extends Failure {
  const NetworkFailure({required super.message, super.code});
}

final class SyncFailure extends Failure {
  const SyncFailure({required super.message, super.code});
}

final class AuthFailure extends Failure {
  const AuthFailure({required super.message, super.code});
}

