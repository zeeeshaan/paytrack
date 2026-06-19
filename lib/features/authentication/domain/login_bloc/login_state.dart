import 'package:equatable/equatable.dart';
import 'package:paytrack/features/authentication/data/models/auth_destination.dart';

enum LoginStatus {
  initial,
  loading,
  validationError,
  success,
  failure,
}

/// State emitted by [LoginBloc].
class LoginState extends Equatable {
  const LoginState({
    this.status = LoginStatus.initial,
    this.rememberMe = false,
    this.savedEmail = '',
    this.destination,
    this.failureMessage,
    this.emailError,
    this.passwordError,
  });

  final LoginStatus status;
  final bool rememberMe;
  final String savedEmail;
  final AuthDestination? destination;
  final String? failureMessage;
  final String? emailError;
  final String? passwordError;

  bool get isLoading => status == LoginStatus.loading;

  LoginState copyWith({
    LoginStatus? status,
    bool? rememberMe,
    String? savedEmail,
    AuthDestination? destination,
    String? failureMessage,
    String? emailError,
    String? passwordError,
    bool clearDestination = false,
    bool clearFailureMessage = false,
    bool clearFieldErrors = false,
  }) {
    return LoginState(
      status: status ?? this.status,
      rememberMe: rememberMe ?? this.rememberMe,
      savedEmail: savedEmail ?? this.savedEmail,
      destination:
          clearDestination ? null : (destination ?? this.destination),
      failureMessage:
          clearFailureMessage ? null : (failureMessage ?? this.failureMessage),
      emailError: clearFieldErrors ? null : (emailError ?? this.emailError),
      passwordError:
          clearFieldErrors ? null : (passwordError ?? this.passwordError),
    );
  }

  @override
  List<Object?> get props => [
        status,
        rememberMe,
        savedEmail,
        destination,
        failureMessage,
        emailError,
        passwordError,
      ];
}
