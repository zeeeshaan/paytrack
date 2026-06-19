import 'package:equatable/equatable.dart';

/// All actions that can happen on the signup screen.
/// UI only dispatches events — it does not contain signup business logic.
sealed class SignupEvent extends Equatable {
  const SignupEvent();

  @override
  List<Object?> get props => [];
}

/// Fired when user taps "Sign Up".
/// BLoC validates fields, then calls [AuthRepository.signUp].
class SignupSubmitted extends SignupEvent {
  const SignupSubmitted({
    required this.fullName,
    required this.email,
    required this.phone,
    required this.password,
    required this.confirmPassword,
  });

  final String fullName;
  final String email;
  final String phone;
  final String password;
  final String confirmPassword;

  @override
  List<Object?> get props => [
        fullName,
        email,
        phone,
        password,
        confirmPassword,
      ];
}

/// Resets bloc back to initial state (useful after showing error/success).
class SignupReset extends SignupEvent {
  const SignupReset();
}
