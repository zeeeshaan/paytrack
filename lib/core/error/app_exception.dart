class AppException implements Exception {
  const AppException({
    required this.message,
    this.code,
    this.details,
    this.stackTrace,
    this.type = AppExceptionType.unknown,
  });

  final String message;
  final String? code;
  final Object? details;
  final StackTrace? stackTrace;
  final AppExceptionType type;

  factory AppException.network({
    String message = 'No internet connection. Please check your network.',
    String? code,
    Object? details,
    StackTrace? stackTrace,
  }) {
    return AppException(
      message: message,
      code: code,
      details: details,
      stackTrace: stackTrace,
      type: AppExceptionType.network,
    );
  }

  factory AppException.timeout({
    String message = 'Request timed out. Please try again.',
    String? code,
    Object? details,
    StackTrace? stackTrace,
  }) {
    return AppException(
      message: message,
      code: code,
      details: details,
      stackTrace: stackTrace,
      type: AppExceptionType.timeout,
    );
  }

  factory AppException.auth({
    String message = 'Authentication failed. Please login again.',
    String? code,
    Object? details,
    StackTrace? stackTrace,
  }) {
    return AppException(
      message: message,
      code: code,
      details: details,
      stackTrace: stackTrace,
      type: AppExceptionType.auth,
    );
  }

  factory AppException.permission({
    String message = 'You do not have permission to perform this action.',
    String? code,
    Object? details,
    StackTrace? stackTrace,
  }) {
    return AppException(
      message: message,
      code: code,
      details: details,
      stackTrace: stackTrace,
      type: AppExceptionType.permission,
    );
  }

  factory AppException.validation({
    String message = 'Invalid data. Please check and try again.',
    String? code,
    Object? details,
    StackTrace? stackTrace,
  }) {
    return AppException(
      message: message,
      code: code,
      details: details,
      stackTrace: stackTrace,
      type: AppExceptionType.validation,
    );
  }

  factory AppException.notFound({
    String message = 'Requested data was not found.',
    String? code,
    Object? details,
    StackTrace? stackTrace,
  }) {
    return AppException(
      message: message,
      code: code,
      details: details,
      stackTrace: stackTrace,
      type: AppExceptionType.notFound,
    );
  }

  factory AppException.server({
    String message = 'Server error. Please try again later.',
    String? code,
    Object? details,
    StackTrace? stackTrace,
  }) {
    return AppException(
      message: message,
      code: code,
      details: details,
      stackTrace: stackTrace,
      type: AppExceptionType.server,
    );
  }

  factory AppException.database({
    String message = 'Database error. Please try again.',
    String? code,
    Object? details,
    StackTrace? stackTrace,
  }) {
    return AppException(
      message: message,
      code: code,
      details: details,
      stackTrace: stackTrace,
      type: AppExceptionType.database,
    );
  }

  factory AppException.storage({
    String message = 'File storage error. Please try again.',
    String? code,
    Object? details,
    StackTrace? stackTrace,
  }) {
    return AppException(
      message: message,
      code: code,
      details: details,
      stackTrace: stackTrace,
      type: AppExceptionType.storage,
    );
  }

  factory AppException.parsing({
    String message = 'Data format error. Please try again.',
    String? code,
    Object? details,
    StackTrace? stackTrace,
  }) {
    return AppException(
      message: message,
      code: code,
      details: details,
      stackTrace: stackTrace,
      type: AppExceptionType.parsing,
    );
  }

  factory AppException.unknown({
    String message = 'Something went wrong. Please try again.',
    String? code,
    Object? details,
    StackTrace? stackTrace,
  }) {
    return AppException(
      message: message,
      code: code,
      details: details,
      stackTrace: stackTrace,
      type: AppExceptionType.unknown,
    );
  }

  @override
  String toString() {
    return 'AppException(type: $type, code: $code, message: $message)';
  }
}

enum AppExceptionType {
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