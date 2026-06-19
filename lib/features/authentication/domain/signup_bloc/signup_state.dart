import 'package:equatable/equatable.dart';
import 'package:paytrack/features/authentication/data/models/user_profile.dart';

/// Current status of signup flow.
enum SignupStatus {
  initial,
  loading,
  validationError,
  success,
  failure,
}

/// State emitted by [SignupBloc].
/// UI listens to this and only renders based on these values.
class SignupState extends Equatable {
  const SignupState({
    this.status = SignupStatus.initial,
    this.userProfile,
    this.failureMessage,
    this.nameError,
    this.emailError,
    this.phoneError,
    this.passwordError,
    this.confirmPasswordError,
  });

  final SignupStatus status;
  final UserProfile? userProfile;
  final String? failureMessage;

  /// Field-level validation errors shown under each input.
  final String? nameError;
  final String? emailError;
  final String? phoneError;
  final String? passwordError;
  final String? confirmPasswordError;

  bool get isLoading => status == SignupStatus.loading;

  bool get hasValidationError => status == SignupStatus.validationError;

  SignupState copyWith({
    SignupStatus? status,
    UserProfile? userProfile,
    String? failureMessage,
    String? nameError,
    String? emailError,
    String? phoneError,
    String? passwordError,
    String? confirmPasswordError,
    bool clearUserProfile = false,
    bool clearFailureMessage = false,
    bool clearFieldErrors = false,
  }) {
    return SignupState(
      status: status ?? this.status,
      userProfile: clearUserProfile ? null : (userProfile ?? this.userProfile),
      failureMessage:
          clearFailureMessage ? null : (failureMessage ?? this.failureMessage),
      nameError: clearFieldErrors ? null : (nameError ?? this.nameError),
      emailError: clearFieldErrors ? null : (emailError ?? this.emailError),
      phoneError: clearFieldErrors ? null : (phoneError ?? this.phoneError),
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
        userProfile,
        failureMessage,
        nameError,
        emailError,
        phoneError,
        passwordError,
        confirmPasswordError,
      ];
}
