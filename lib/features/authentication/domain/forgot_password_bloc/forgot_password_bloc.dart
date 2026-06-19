import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:paytrack/core/constants/app_assets.dart';
import 'package:paytrack/core/constants/app_strings.dart';
import 'package:paytrack/core/error/error_handler.dart';
import 'package:paytrack/features/authentication/data/repo/auth_repository.dart';
import 'package:paytrack/features/authentication/domain/forgot_password_bloc/forgot_password_event.dart';
import 'package:paytrack/features/authentication/domain/forgot_password_bloc/forgot_password_state.dart';

/// Business logic for forgot-password screen.
class ForgotPasswordBloc
    extends Bloc<ForgotPasswordEvent, ForgotPasswordState> {
  ForgotPasswordBloc({AuthRepository? authRepository})
      : _authRepository = authRepository ?? AuthRepository(),
        super(const ForgotPasswordState()) {
    on<ForgotPasswordSubmitted>(_onSubmitted);
  }

  final AuthRepository _authRepository;

  Future<void> _onSubmitted(
    ForgotPasswordSubmitted event,
    Emitter<ForgotPasswordState> emit,
  ) async {
    final emailError = _validateEmail(event.email);
    if (emailError != null) {
      emit(
        ForgotPasswordState(
          status: ForgotPasswordStatus.validationError,
          emailError: emailError,
        ),
      );
      return;
    }

    emit(
      state.copyWith(
        status: ForgotPasswordStatus.loading,
        clearFieldErrors: true,
        clearFailureMessage: true,
      ),
    );

    try {
      await _authRepository.sendPasswordResetEmail(event.email);

      emit(
        state.copyWith(
          status: ForgotPasswordStatus.success,
          submittedEmail: event.email.trim(),
          clearFailureMessage: true,
          clearFieldErrors: true,
        ),
      );
    } catch (error) {
      final failure = ErrorHandler.handle(error);
      emit(
        state.copyWith(
          status: ForgotPasswordStatus.failure,
          failureMessage: failure.message,
        ),
      );
    }
  }

  String? _validateEmail(String value) {
    final trimmed = value.trim();
    if (trimmed.isEmpty) return AppStrings.emailRequired;
    if (!RegExp(AppConstants.emailRegex).hasMatch(trimmed)) {
      return AppStrings.emailInvalid;
    }
    return null;
  }
}
