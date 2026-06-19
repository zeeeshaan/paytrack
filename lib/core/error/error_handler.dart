import 'dart:async';
import 'dart:io';

import 'app_exception.dart';
import 'failure.dart';

class ErrorHandler {
  const ErrorHandler._();

  static Failure handle(Object error, [StackTrace? stackTrace]) {
    if (error is Failure) {
      return error;
    }

    if (error is AppException) {
      return Failure.fromException(error);
    }

    final exception = toException(error, stackTrace);
    return Failure.fromException(exception);
  }

  static AppException toException(Object error, [StackTrace? stackTrace]) {
    if (error is AppException) {
      return error;
    }

    if (error is SocketException) {
      return AppException.network(
        message: 'No internet connection. Please check your network.',
        details: error,
        stackTrace: stackTrace,
      );
    }

    if (error is TimeoutException) {
      return AppException.timeout(
        message: 'Request timed out. Please try again.',
        details: error,
        stackTrace: stackTrace,
      );
    }

    if (error is FormatException) {
      return AppException.parsing(
        message: 'Invalid data format received.',
        details: error,
        stackTrace: stackTrace,
      );
    }

    if (error is ArgumentError) {
      return AppException.validation(
        message: error.message?.toString() ?? 'Invalid input provided.',
        details: error,
        stackTrace: stackTrace,
      );
    }

    final runtimeType = error.runtimeType.toString().toLowerCase();
    final message = _extractMessage(error);

    // Supabase AuthException
    if (runtimeType.contains('authexception')) {
      final code = _extractCode(error);
      final lowerMessage = message?.toLowerCase() ?? '';

      if (code == 'over_email_send_rate_limit' ||
          lowerMessage.contains('email rate limit')) {
        return AppException.auth(
          message:
              'Too many emails were sent from this app. Please wait about an hour, or turn off email confirmation in Supabase for testing.',
          code: code,
          details: error,
          stackTrace: stackTrace,
        );
      }

      return AppException.auth(
        message: message ?? 'Authentication failed. Please login again.',
        code: code,
        details: error,
        stackTrace: stackTrace,
      );
    }

    // Supabase PostgrestException / database exception
    if (runtimeType.contains('postgrestexception')) {
      final code = _extractCode(error);
      if (code == 'PGRST205') {
        return AppException.database(
          message:
              'A required database table is missing in Supabase. Please run the latest SQL migration.',
          code: code,
          details: error,
          stackTrace: stackTrace,
        );
      }

      if (code == 'PGRST116' ||
          (message?.toLowerCase().contains('single json') ?? false)) {
        return AppException.database(
          message:
              'Expected profile or business data was not found. Please try again or complete setup.',
          code: code,
          details: error,
          stackTrace: stackTrace,
        );
      }

      return AppException.database(
        message: message ?? 'Database error. Please try again.',
        code: code,
        details: error,
        stackTrace: stackTrace,
      );
    }

    // Supabase StorageException
    if (runtimeType.contains('storageexception')) {
      return AppException.storage(
        message: message ?? 'File storage error. Please try again.',
        code: _extractCode(error),
        details: error,
        stackTrace: stackTrace,
      );
    }

    // Supabase FunctionsException
    if (runtimeType.contains('functionsexception')) {
      return AppException.server(
        message: message ?? 'Server function error. Please try again.',
        code: _extractCode(error),
        details: error,
        stackTrace: stackTrace,
      );
    }

    return AppException.unknown(
      message: message ?? 'Something went wrong. Please try again.',
      details: error,
      stackTrace: stackTrace,
    );
  }

  static String message(Object error) {
    return handle(error).message;
  }

  static String? _extractMessage(Object error) {
    try {
      final dynamic dynamicError = error;
      final dynamic value = dynamicError.message;

      if (value == null) return null;

      final message = value.toString().trim();

      if (message.isEmpty) return null;

      return message;
    } catch (_) {
      final text = error.toString().trim();

      if (text.isEmpty) return null;

      if (text.startsWith('Exception: ')) {
        return text.replaceFirst('Exception: ', '');
      }

      return text;
    }
  }

  static String? _extractCode(Object error) {
    try {
      final dynamic dynamicError = error;
      final dynamic value = dynamicError.code;

      if (value == null) return null;

      final code = value.toString().trim();

      if (code.isEmpty) return null;

      return code;
    } catch (_) {
      return null;
    }
  }
}