import 'app_exception.dart';

class Failure {
  const Failure({
    required this.message,
    this.code,
    this.details,
    this.type = FailureType.unknown,
  });

  final String message;
  final String? code;
  final Object? details;
  final FailureType type;

  factory Failure.fromException(AppException exception) {
    return Failure(
      message: exception.message,
      code: exception.code,
      details: exception.details,
      type: _mapExceptionType(exception.type),
    );
  }

  factory Failure.network({
    String message = 'No internet connection. Please check your network.',
    String? code,
    Object? details,
  }) {
    return Failure(
      message: message,
      code: code,
      details: details,
      type: FailureType.network,
    );
  }

  factory Failure.timeout({
    String message = 'Request timed out. Please try again.',
    String? code,
    Object? details,
  }) {
    return Failure(
      message: message,
      code: code,
      details: details,
      type: FailureType.timeout,
    );
  }

  factory Failure.auth({
    String message = 'Authentication failed. Please login again.',
    String? code,
    Object? details,
  }) {
    return Failure(
      message: message,
      code: code,
      details: details,
      type: FailureType.auth,
    );
  }

  factory Failure.permission({
    String message = 'You do not have permission to perform this action.',
    String? code,
    Object? details,
  }) {
    return Failure(
      message: message,
      code: code,
      details: details,
      type: FailureType.permission,
    );
  }

  factory Failure.validation({
    String message = 'Invalid data. Please check and try again.',
    String? code,
    Object? details,
  }) {
    return Failure(
      message: message,
      code: code,
      details: details,
      type: FailureType.validation,
    );
  }

  factory Failure.notFound({
    String message = 'Requested data was not found.',
    String? code,
    Object? details,
  }) {
    return Failure(
      message: message,
      code: code,
      details: details,
      type: FailureType.notFound,
    );
  }

  factory Failure.server({
    String message = 'Server error. Please try again later.',
    String? code,
    Object? details,
  }) {
    return Failure(
      message: message,
      code: code,
      details: details,
      type: FailureType.server,
    );
  }

  factory Failure.database({
    String message = 'Database error. Please try again.',
    String? code,
    Object? details,
  }) {
    return Failure(
      message: message,
      code: code,
      details: details,
      type: FailureType.database,
    );
  }

  factory Failure.storage({
    String message = 'File storage error. Please try again.',
    String? code,
    Object? details,
  }) {
    return Failure(
      message: message,
      code: code,
      details: details,
      type: FailureType.storage,
    );
  }

  factory Failure.parsing({
    String message = 'Data format error. Please try again.',
    String? code,
    Object? details,
  }) {
    return Failure(
      message: message,
      code: code,
      details: details,
      type: FailureType.parsing,
    );
  }

  factory Failure.unknown({
    String message = 'Something went wrong. Please try again.',
    String? code,
    Object? details,
  }) {
    return Failure(
      message: message,
      code: code,
      details: details,
      type: FailureType.unknown,
    );
  }

  bool get isNetwork => type == FailureType.network;
  bool get isAuth => type == FailureType.auth;
  bool get isPermission => type == FailureType.permission;
  bool get isValidation => type == FailureType.validation;
  bool get isServer => type == FailureType.server;

  static FailureType _mapExceptionType(AppExceptionType type) {
    switch (type) {
      case AppExceptionType.network:
        return FailureType.network;
      case AppExceptionType.timeout:
        return FailureType.timeout;
      case AppExceptionType.auth:
        return FailureType.auth;
      case AppExceptionType.permission:
        return FailureType.permission;
      case AppExceptionType.validation:
        return FailureType.validation;
      case AppExceptionType.notFound:
        return FailureType.notFound;
      case AppExceptionType.server:
        return FailureType.server;
      case AppExceptionType.database:
        return FailureType.database;
      case AppExceptionType.storage:
        return FailureType.storage;
      case AppExceptionType.parsing:
        return FailureType.parsing;
      case AppExceptionType.unknown:
        return FailureType.unknown;
    }
  }

  @override
  String toString() {
    return 'Failure(type: $type, code: $code, message: $message)';
  }
}

enum FailureType {
  network,
  timeout,
  auth,
  permission,
  validation,
  notFound,
  server,
  database,
  storage,
  parsing,
  unknown,
}