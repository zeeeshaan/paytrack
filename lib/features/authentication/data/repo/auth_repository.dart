import 'package:paytrack/core/config/supabase_client.dart';
import 'package:paytrack/core/config/supabase_config.dart';
import 'package:paytrack/core/error/app_exception.dart';
import 'package:paytrack/core/error/error_handler.dart';
import 'package:paytrack/features/authentication/data/local/auth_preferences.dart';
import 'package:paytrack/features/authentication/data/models/auth_destination.dart';
import 'package:paytrack/features/authentication/data/models/login_request.dart';
import 'package:paytrack/features/authentication/data/models/signup_request.dart';
import 'package:paytrack/features/authentication/data/models/user_profile.dart';
import 'package:paytrack/features/business_setup/data/repo/business_repository.dart';
import 'package:paytrack/features/setting_screen/data/repo/profile_repository.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

/// Data layer: talks directly to Supabase.
/// UI and BLoC should never call Supabase directly — use this repo instead.
class AuthRepository {
  AuthRepository({
    SupabaseClient? supabaseClient,
    AuthPreferences? authPreferences,
    BusinessRepository? businessRepository,
    ProfileRepository? profileRepository,
  })  : _supabaseClient = supabaseClient ?? AppSupabaseClient.instance,
        _authPreferences = authPreferences ?? AuthPreferences(),
        _businessRepository = businessRepository ?? BusinessRepository(),
        _profileRepository = profileRepository ?? ProfileRepository();

  final SupabaseClient _supabaseClient;
  final AuthPreferences _authPreferences;
  final BusinessRepository _businessRepository;
  final ProfileRepository _profileRepository;

  Session? get currentSession => _supabaseClient.auth.currentSession;

  /// Registers a new user in Supabase Auth.
  /// Profile row is auto-created by the DB trigger we added in Supabase SQL.
  Future<UserProfile> signUp(SignupRequest request) async {
    try {
      final email = request.email.trim();
      final password = request.password;

      final response = await _supabaseClient.auth.signUp(
        email: email,
        password: password,
        data: {
          'full_name': request.fullName.trim(),
          'phone': request.phone.trim(),
        },
      );

      var user = response.user;

      if (user == null) {
        throw AppException.auth(
          message: 'Signup failed. Please try again.',
        );
      }

      // Supabase may return a user without an active session (e.g. email
      // confirm flow). Sign in immediately so business setup can save data.
      if (_supabaseClient.auth.currentSession == null) {
        try {
          final signIn = await _supabaseClient.auth.signInWithPassword(
            email: email,
            password: password,
          );
          user = signIn.user ?? user;
        } catch (_) {
          // Handled below if session is still missing.
        }
      }

      if (_supabaseClient.auth.currentSession == null) {
        throw AppException.auth(
          message:
              'Please verify your email, then log in to finish business setup.',
        );
      }

      final activeUser = _supabaseClient.auth.currentUser ?? user;
      if (activeUser == null) {
        throw AppException.auth(
          message: 'Signup failed. Please try again.',
        );
      }

      await _authPreferences.setRememberMe(true);
      await _authPreferences.setSavedEmail(email);

      try {
        await _profileRepository.ensureProfile(
          UserProfile.fromAuthUser(activeUser),
        );
      } catch (_) {}

      return UserProfile.fromAuthUser(activeUser);
    } catch (error, stackTrace) {
      throw ErrorHandler.toException(error, stackTrace);
    }
  }

  /// Signs in with email/password from Supabase Auth.
  Future<UserProfile> signIn(LoginRequest request) async {
    try {
      final response = await _supabaseClient.auth.signInWithPassword(
        email: request.email.trim(),
        password: request.password,
      );

      final user = response.user;
      if (user == null) {
        throw AppException.auth(
          message: 'Login failed. Please try again.',
        );
      }

      // Remember me controls whether session stays after app restart.
      await _authPreferences.setRememberMe(request.rememberMe);
      if (request.rememberMe) {
        await _authPreferences.setSavedEmail(request.email);
      } else {
        await _authPreferences.clearSavedEmail();
      }

      return UserProfile.fromAuthUser(user);
    } catch (error, stackTrace) {
      throw ErrorHandler.toException(error, stackTrace);
    }
  }

  /// Decides where user should land after login or on app open.
  Future<AuthDestination> resolveAuthDestination() async {
    final session = currentSession;
    if (session == null) {
      return AuthDestination.login;
    }

    final rememberMe = await _authPreferences.getRememberMe();
    if (!rememberMe) {
      // User did not choose remember me — clear session on next app open.
      await _supabaseClient.auth.signOut();
      return AuthDestination.login;
    }

    return _resolveDestinationForUser(session.user.id);
  }

  /// Used right after a fresh login/signup while session is active.
  Future<AuthDestination> resolveDestinationForCurrentUser() async {
    final user = _supabaseClient.auth.currentUser;
    if (user == null) {
      return AuthDestination.login;
    }

    return _resolveDestinationForUser(user.id);
  }

  Future<AuthDestination> _resolveDestinationForUser(String userId) async {
    final hasBusiness = await _businessRepository.hasBusinessProfile(userId);
    return hasBusiness ? AuthDestination.home : AuthDestination.businessSetup;
  }

  Future<String?> getSavedEmail() => _authPreferences.getSavedEmail();

  Future<bool> getRememberMe() => _authPreferences.getRememberMe();

  /// Sends password reset email with app deep-link redirect.
  Future<void> sendPasswordResetEmail(String email) async {
    try {
      await _supabaseClient.auth.resetPasswordForEmail(
        email.trim(),
        redirectTo: SupabaseConfig.passwordResetRedirectUrl,
      );
    } catch (error, stackTrace) {
      throw ErrorHandler.toException(error, stackTrace);
    }
  }

  /// Updates password after user opens reset link from email.
  Future<void> updatePassword(String newPassword) async {
    try {
      await _supabaseClient.auth.updateUser(
        UserAttributes(password: newPassword),
      );
    } catch (error, stackTrace) {
      throw ErrorHandler.toException(error, stackTrace);
    }
  }
}
