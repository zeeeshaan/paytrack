import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:paytrack/core/constants/app_assets.dart';
import 'package:paytrack/core/constants/app_strings.dart';
import 'package:paytrack/core/error/error_handler.dart';
import 'package:paytrack/features/authentication/data/repo/auth_repository.dart';
import 'package:paytrack/features/authentication/domain/reset_password_bloc/reset_password_event.dart';
import 'package:paytrack/features/authentication/domain/reset_password_bloc/reset_password_state.dart';

/// Business logic for reset-password screen (opened from email deep link).
class ResetPasswordBloc extends Bloc<ResetPasswordEvent, ResetPasswordState> {
  ResetPasswordBloc({AuthRepository? authRepository})
      : _authRepository = authRepository ?? AuthRepository(),
        super(const ResetPasswordState()) {
    on<ResetPasswordSubmitted>(_onSubmitted);
  }

  final AuthRepository _authRepository;

  Future<void> _onSubmitted(
    ResetPasswordSubmitted event,
    Emitter<ResetPasswordState> emit,
  ) async {
    final passwordError = _validatePassword(event.password);
    final confirmPasswordError = _validateConfirmPassword(
      event.password,
      event.confirmPassword,
    );

    if (passwordError != null || confirmPasswordError != null) {
      emit(
        ResetPasswordState(
          status: ResetPasswordStatus.validationError,
          passwordError: passwordError,
          confirmPasswordError: confirmPasswordError,
        ),
      );
      return;
    }

    emit(
      state.copyWith(
        status: ResetPasswordStatus.loading,
        clearFieldErrors: true,
        clearFailureMessage: true,
      ),
    );

    try {
      await _authRepository.updatePassword(event.password);

      emit(
        state.copyWith(
          status: ResetPasswordStatus.success,
          clearFailureMessage: true,
          clearFieldErrors: true,
        ),
      );
    } catch (error) {
      final failure = ErrorHandler.handle(error);
      emit(
        state.copyWith(
          status: ResetPasswordStatus.failure,
          failureMessage: failure.message,
        ),
      );
    }
  }

  String? _validatePassword(String value) {
    if (value.isEmpty) return AppStrings.passwordRequired;
    if (value.length < AppConstants.minPasswordLength) {
      return AppStrings.passwordMinLength;
    }
    return null;
  }

  String? _validateConfirmPassword(String password, String confirmPassword) {
    if (confirmPassword.isEmpty) return 'Confirm password is required';
    if (confirmPassword != password) return 'Passwords do not match';
    return null;
  }
}
