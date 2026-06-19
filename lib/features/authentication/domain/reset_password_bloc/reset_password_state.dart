import 'package:equatable/equatable.dart';

enum ResetPasswordStatus {
  initial,
  loading,
  validationError,
  success,
  failure,
}

class ResetPasswordState extends Equatable {
  const ResetPasswordState({
    this.status = ResetPasswordStatus.initial,
    this.failureMessage,
    this.passwordError,
    this.confirmPasswordError,
  });

  final ResetPasswordStatus status;
  final String? failureMessage;
  final String? passwordError;
  final String? confirmPasswordError;

  bool get isLoading => status == ResetPasswordStatus.loading;

  ResetPasswordState copyWith({
    ResetPasswordStatus? status,
    String? failureMessage,
    String? passwordError,
    String? confirmPasswordError,
    bool clearFailureMessage = false,
    bool clearFieldErrors = false,
  }) {
    return ResetPasswordState(
      status: status ?? this.status,
      failureMessage:
          clearFailureMessage ? null : (failureMessage ?? this.failureMessage),
      passwordError:
          clearFieldErrors ? null : (passwordError ?? this.passwordError),
      confirmPasswordError: clearFieldErrors
          ? null
          : (confirmPasswordError ?? this.confirmPasswordError),
    );
  }

  @override
  List<Object?> get props => [
        status,
        failureMessage,
        passwordError,
        confirmPasswordError,
      ];
}
