import 'package:equatable/equatable.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

/// User profile returned after successful signup/login.
/// Maps Supabase auth user + metadata to an app-friendly model.
class UserProfile extends Equatable {
  const UserProfile({
    required this.id,
    required this.fullName,
    required this.email,
    required this.phone,
  });

  final String id;
  final String fullName;
  final String email;
  final String phone;

  /// Builds profile from Supabase auth user.
  /// `full_name` and `phone` come from signup metadata.
  factory UserProfile.fromAuthUser(User user) {
    final metadata = user.userMetadata ?? <String, dynamic>{};

    return UserProfile(
      id: user.id,
      fullName: (metadata['full_name'] as String?)?.trim() ?? '',
      email: user.email?.trim() ?? '',
      phone: (metadata['phone'] as String?)?.trim() ?? '',
    );
  }

  /// Builds profile from Supabase `profiles` table row.
  factory UserProfile.fromProfilesJson(Map<String, dynamic> json) {
    return UserProfile(
      id: json['id'] as String,
      fullName: (json['full_name'] as String?)?.trim() ?? '',
      email: (json['email'] as String?)?.trim() ?? '',
      phone: (json['phone'] as String?)?.trim() ?? '',
    );
  }

  @override
  List<Object?> get props => [id, fullName, email, phone];
}
