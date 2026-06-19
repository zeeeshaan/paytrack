import 'package:equatable/equatable.dart';

enum ForgotPasswordStatus {
  initial,
  loading,
  validationError,
  success,
  failure,
}

class ForgotPasswordState extends Equatable {
  const ForgotPasswordState({
    this.status = ForgotPasswordStatus.initial,
    this.submittedEmail = '',
    this.failureMessage,
    this.emailError,
  });

  final ForgotPasswordStatus status;
  final String submittedEmail;
  final String? failureMessage;
  final String? emailError;

  bool get isLoading => status == ForgotPasswordStatus.loading;

  ForgotPasswordState copyWith({
    ForgotPasswordStatus? status,
    String? submittedEmail,
    String? failureMessage,
    String? emailError,
    bool clearFailureMessage = false,
    bool clearFieldErrors = false,
  }) {
    return ForgotPasswordState(
      status: status ?? this.status,
      submittedEmail: submittedEmail ?? this.submittedEmail,
      failureMessage:
          clearFailureMessage ? null : (failureMessage ?? this.failureMessage),
      emailError: clearFieldErrors ? null : (emailError ?? this.emailError),
    );
  }

  @override
  List<Object?> get props => [
        status,
        submittedEmail,
        failureMessage,
        emailError,
      ];
}
