import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:paytrack/core/constants/app_assets.dart';
import 'package:paytrack/core/constants/app_strings.dart';
import 'package:paytrack/core/error/error_handler.dart';
import 'package:paytrack/features/authentication/data/models/login_request.dart';
import 'package:paytrack/features/authentication/data/repo/auth_repository.dart';
import 'package:paytrack/features/authentication/domain/login_bloc/login_event.dart';
import 'package:paytrack/features/authentication/domain/login_bloc/login_state.dart';

/// Business logic for login screen.
/// Flow: UI event -> validate -> repository -> decide destination -> UI navigates.
class LoginBloc extends Bloc<LoginEvent, LoginState> {
  LoginBloc({AuthRepository? authRepository})
      : _authRepository = authRepository ?? AuthRepository(),
        super(const LoginState()) {
    on<LoginInitialized>(_onInitialized);
    on<LoginSubmitted>(_onLoginSubmitted);
    on<LoginRememberMeChanged>(_onRememberMeChanged);
  }

  final AuthRepository _authRepository;

  Future<void> _onInitialized(
    LoginInitialized event,
    Emitter<LoginState> emit,
  ) async {
    final rememberMe = await _authRepository.getRememberMe();
    final savedEmail = await _authRepository.getSavedEmail();

    emit(
      state.copyWith(
        rememberMe: rememberMe,
        savedEmail: savedEmail ?? '',
      ),
    );
  }

  void _onRememberMeChanged(
    LoginRememberMeChanged event,
    Emitter<LoginState> emit,
  ) {
    emit(state.copyWith(rememberMe: event.rememberMe));
  }

  Future<void> _onLoginSubmitted(
    LoginSubmitted event,
    Emitter<LoginState> emit,
  ) async {
    final validationState = _validate(event);
    if (validationState != null) {
      emit(validationState);
      return;
    }

    emit(
      state.copyWith(
        status: LoginStatus.loading,
        clearFieldErrors: true,
        clearFailureMessage: true,
        clearDestination: true,
      ),
    );

    try {
      final request = LoginRequest(
        email: event.email,
        password: event.password,
        rememberMe: event.rememberMe,
      );

      await _authRepository.signIn(request);

      // Route: business setup if no profile, otherwise home.
      final destination =
          await _authRepository.resolveDestinationForCurrentUser();

      emit(
        state.copyWith(
          status: LoginStatus.success,
          destination: destination,
          rememberMe: event.rememberMe,
          clearFailureMessage: true,
          clearFieldErrors: true,
        ),
      );
    } catch (error) {
      final failure = ErrorHandler.handle(error);
      emit(
        state.copyWith(
          status: LoginStatus.failure,
          failureMessage: failure.message,
          clearDestination: true,
        ),
      );
    }
  }

  LoginState? _validate(LoginSubmitted event) {
    final emailError = _validateEmail(event.email);
    final passwordError = _validatePassword(event.password);

    if (emailError == null && passwordError == null) return null;

    return LoginState(
      status: LoginStatus.validationError,
      rememberMe: event.rememberMe,
      emailError: emailError,
      passwordError: passwordError,
    );
  }

  String? _validateEmail(String value) {
    final trimmed = value.trim();
    if (trimmed.isEmpty) return AppStrings.emailRequired;
    if (!RegExp(AppConstants.emailRegex).hasMatch(trimmed)) {
      return AppStrings.emailInvalid;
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
}
