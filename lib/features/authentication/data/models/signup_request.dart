import 'package:equatable/equatable.dart';

/// Input model for signup.
/// UI collects these fields and passes them to [AuthRepository.signUp].
class SignupRequest extends Equatable {
  const SignupRequest({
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
