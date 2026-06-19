import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:paytrack/core/constants/app_assets.dart';
import 'package:paytrack/core/constants/app_strings.dart';
import 'package:paytrack/core/error/error_handler.dart';
import 'package:paytrack/features/authentication/data/models/signup_request.dart';
import 'package:paytrack/features/authentication/data/repo/auth_repository.dart';
import 'package:paytrack/features/authentication/domain/signup_bloc/signup_event.dart';
import 'package:paytrack/features/authentication/domain/signup_bloc/signup_state.dart';

/// Business logic for signup screen.
/// Flow: UI event -> validate -> repository -> emit state -> UI reacts.
class SignupBloc extends Bloc<SignupEvent, SignupState> {
  SignupBloc({AuthRepository? authRepository})
      : _authRepository = authRepository ?? AuthRepository(),
        super(const SignupState()) {
    on<SignupSubmitted>(_onSignupSubmitted);
    on<SignupReset>(_onSignupReset);
  }

  final AuthRepository _authRepository;

  Future<void> _onSignupSubmitted(
    SignupSubmitted event,
    Emitter<SignupState> emit,
  ) async {
    // Step 1: Validate all fields before calling Supabase.
    final validationState = _validate(event);
    if (validationState != null) {
      emit(validationState);
      return;
    }

    // Step 2: Show loading while API call is in progress.
    emit(
      state.copyWith(
        status: SignupStatus.loading,
        clearFieldErrors: true,
        clearFailureMessage: true,
        clearUserProfile: true,
      ),
    );

    try {
      // Step 3: Call repository (data layer).
      final request = SignupRequest(
        fullName: event.fullName,
        email: event.email,
        phone: event.phone,
        password: event.password,
        confirmPassword: event.confirmPassword,
      );

      final userProfile = await _authRepository.signUp(request);

      // Step 4: Success — UI can navigate to business setup.
      emit(
        state.copyWith(
          status: SignupStatus.success,
          userProfile: userProfile,
          clearFailureMessage: true,
          clearFieldErrors: true,
        ),
      );
    } catch (error) {
      // Step 5: Failure — UI shows toast/snackbar from failureMessage.
      final failure = ErrorHandler.handle(error);
      emit(
        state.copyWith(
          status: SignupStatus.failure,
          failureMessage: failure.message,
          clearUserProfile: true,
        ),
      );
    }
  }

  void _onSignupReset(SignupReset event, Emitter<SignupState> emit) {
    emit(const SignupState());
  }

  /// Returns validation error state, or null if all fields are valid.
  SignupState? _validate(SignupSubmitted event) {
    final nameError = _validateName(event.fullName);
    final emailError = _validateEmail(event.email);
    final phoneError = _validatePhone(event.phone);
    final passwordError = _validatePassword(event.password);
    final confirmPasswordError = _validateConfirmPassword(
      event.password,
      event.confirmPassword,
    );

    final hasError = nameError != null ||
        emailError != null ||
        phoneError != null ||
        passwordError != null ||
        confirmPasswordError != null;

    if (!hasError) return null;

    return SignupState(
      status: SignupStatus.validationError,
      nameError: nameError,
      emailError: emailError,
      phoneError: phoneError,
      passwordError: passwordError,
      confirmPasswordError: confirmPasswordError,
    );
  }

  String? _validateName(String value) {
    final trimmed = value.trim();
    if (trimmed.isEmpty) return 'Name is required';
    if (trimmed.length < 2) return 'Name must be at least 2 characters';
    return null;
  }

  String? _validateEmail(String value) {
    final trimmed = value.trim();
    if (trimmed.isEmpty) return AppStrings.emailRequired;
    if (!RegExp(AppConstants.emailRegex).hasMatch(trimmed)) {
      return AppStrings.emailInvalid;
    }
    return null;
  }

  String? _validatePhone(String value) {
    final digitsOnly = value.replaceAll(RegExp(r'\D'), '');
    if (digitsOnly.isEmpty) return 'Phone number is required';
    if (digitsOnly.length < 10) {
      return 'Phone number must be at least 10 digits';
    }
    return null;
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
