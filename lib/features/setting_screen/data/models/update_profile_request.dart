import 'package:equatable/equatable.dart';

/// Input for updating user profile in Supabase `profiles` table.
class UpdateProfileRequest extends Equatable {
  const UpdateProfileRequest({
    required this.fullName,
    required this.phone,
  });

  final String fullName;
  final String phone;

  @override
  List<Object?> get props => [fullName, phone];
}
