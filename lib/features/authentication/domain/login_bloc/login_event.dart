import 'package:equatable/equatable.dart';

/// All actions that can happen on the login screen.
sealed class LoginEvent extends Equatable {
  const LoginEvent();

  @override
  List<Object?> get props => [];
}

/// Loads saved email + remember me preference for the form.
class LoginInitialized extends LoginEvent {
  const LoginInitialized();
}

/// Fired when user taps "Sign In".
class LoginSubmitted extends LoginEvent {
  const LoginSubmitted({
    required this.email,
    required this.password,
    required this.rememberMe,
  });

  final String email;
  final String password;
  final bool rememberMe;

  @override
  List<Object?> get props => [email, password, rememberMe];
}

/// User toggles remember me checkbox.
class LoginRememberMeChanged extends LoginEvent {
  const LoginRememberMeChanged(this.rememberMe);

  final bool rememberMe;

  @override
  List<Object?> get props => [rememberMe];
}
