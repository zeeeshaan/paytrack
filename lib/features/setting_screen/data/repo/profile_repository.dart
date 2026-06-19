import 'package:paytrack/core/config/supabase_client.dart';
import 'package:paytrack/core/error/app_exception.dart';
import 'package:paytrack/core/error/error_handler.dart';
import 'package:paytrack/features/authentication/data/models/user_profile.dart';
import 'package:paytrack/features/setting_screen/data/models/update_profile_request.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

/// Reads/writes user profile in Supabase `profiles` table.
class ProfileRepository {
  ProfileRepository({SupabaseClient? supabaseClient})
      : _supabaseClient = supabaseClient ?? AppSupabaseClient.instance;

  final SupabaseClient _supabaseClient;

  User? get _currentUser => _supabaseClient.auth.currentUser;

  /// Ensures a profile row exists (e.g. right after signup).
  Future<UserProfile> ensureProfile([UserProfile? seed]) async {
    final user = _currentUser;
    if (user == null) {
      throw AppException.auth(
        message: 'You must be logged in to save profile.',
      );
    }

    final profile = seed ?? UserProfile.fromAuthUser(user);

    try {
      await _upsertProfile(profile);
    } catch (_) {
      // Table may not exist yet — caller can still use auth metadata.
    }

    return getProfile();
  }

  Future<UserProfile> getProfile() async {
    try {
      final user = _currentUser;
      if (user == null) {
        throw AppException.auth(
          message: 'You must be logged in to view profile.',
        );
      }

      final response = await _supabaseClient
          .from('profiles')
          .select()
          .eq('id', user.id)
          .maybeSingle();

      if (response != null) {
        return UserProfile.fromProfilesJson(response);
      }

      final profile = UserProfile.fromAuthUser(user);

      try {
        await _upsertProfile(profile);
        final created = await _supabaseClient
            .from('profiles')
            .select()
            .eq('id', user.id)
            .maybeSingle();
        if (created != null) {
          return UserProfile.fromProfilesJson(created);
        }
      } catch (_) {
        // profiles table missing or RLS — use auth metadata below.
      }

      return profile;
    } catch (error, stackTrace) {
      final user = _currentUser;
      if (user != null) {
        return UserProfile.fromAuthUser(user);
      }
      throw ErrorHandler.toException(error, stackTrace);
    }
  }

  Future<UserProfile> updateProfile(UpdateProfileRequest request) async {
    try {
      final user = _currentUser;
      if (user == null) {
        throw AppException.auth(
          message: 'You must be logged in to update profile.',
        );
      }

      await ensureProfile(
        UserProfile(
          id: user.id,
          fullName: request.fullName.trim(),
          email: user.email ?? '',
          phone: request.phone.trim(),
        ),
      );

      final response = await _supabaseClient
          .from('profiles')
          .update({
            'full_name': request.fullName.trim(),
            'phone': request.phone.trim(),
          })
          .eq('id', user.id)
          .select()
          .maybeSingle();

      await _supabaseClient.auth.updateUser(
        UserAttributes(
          data: {
            'full_name': request.fullName.trim(),
            'phone': request.phone.trim(),
          },
        ),
      );

      if (response != null) {
        return UserProfile.fromProfilesJson(response);
      }

      return UserProfile(
        id: user.id,
        fullName: request.fullName.trim(),
        email: user.email ?? '',
        phone: request.phone.trim(),
      );
    } catch (error, stackTrace) {
      throw ErrorHandler.toException(error, stackTrace);
    }
  }

  Future<void> _upsertProfile(UserProfile profile) async {
    await _supabaseClient.from('profiles').upsert({
      'id': profile.id,
      'full_name': profile.fullName,
      'email': profile.email,
      'phone': profile.phone,
    });
  }
}
