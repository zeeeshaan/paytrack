import 'package:equatable/equatable.dart';

/// Input model for login.
class LoginRequest extends Equatable {
  const LoginRequest({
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
