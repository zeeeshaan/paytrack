import 'dart:io';

import 'package:paytrack/core/config/supabase_client.dart';
import 'package:paytrack/core/error/app_exception.dart';
import 'package:paytrack/core/error/error_handler.dart';
import 'package:paytrack/features/business_setup/data/models/business_profile.dart';
import 'package:paytrack/features/business_setup/data/models/business_setup_request.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

/// Data layer for business profile stored in Supabase.
class BusinessRepository {
  BusinessRepository({SupabaseClient? supabaseClient})
      : _supabaseClient = supabaseClient ?? AppSupabaseClient.instance;

  static const _logoBucket = 'business-logos';

  final SupabaseClient _supabaseClient;

  User? get _currentUser => _supabaseClient.auth.currentUser;

  /// Returns true if user already saved a business profile.
  Future<bool> hasBusinessProfile(String userId) async {
    try {
      final response = await _supabaseClient
          .from('businesses')
          .select('id')
          .eq('user_id', userId)
          .maybeSingle();

      return response != null;
    } catch (error, stackTrace) {
      throw ErrorHandler.toException(error, stackTrace);
    }
  }

  /// Saves or updates business profile for the logged-in user.
  Future<BusinessProfile> saveBusinessProfile(
    BusinessSetupRequest request,
  ) async {
    try {
      final user = _currentUser;
      if (user == null) {
        throw AppException.auth(
          message: 'You must be logged in to save business setup.',
        );
      }

      final logoUrl = await _uploadLogoIfNeeded(request.logoFile, user.id);

      final payload = {
        'user_id': user.id,
        'name': request.name.trim(),
        'email': request.email.trim(),
        'phone': request.phone.trim(),
        'address': request.address.trim(),
        'currency': request.currency.trim(),
        'logo_url': logoUrl,
      };

      final response = await _supabaseClient
          .from('businesses')
          .upsert(payload, onConflict: 'user_id')
          .select()
          .single();

      return BusinessProfile.fromJson(response);
    } catch (error, stackTrace) {
      throw ErrorHandler.toException(error, stackTrace);
    }
  }

  /// Uploads logo to Supabase Storage and returns public URL.
  Future<String?> _uploadLogoIfNeeded(File? logoFile, String userId) async {
    if (logoFile == null) return null;

    final extension = logoFile.path.split('.').last.toLowerCase();
    final storagePath = '$userId/logo.$extension';

    await _supabaseClient.storage.from(_logoBucket).upload(
          storagePath,
          logoFile,
          fileOptions: const FileOptions(upsert: true),
        );

    return _supabaseClient.storage.from(_logoBucket).getPublicUrl(storagePath);
  }

  /// Fetches business profile for the logged-in user.
  Future<BusinessProfile> getBusinessProfile() async {
    try {
      final user = _currentUser;
      if (user == null) {
        throw AppException.auth(
          message: 'You must be logged in to view business profile.',
        );
      }

      final response = await _supabaseClient
          .from('businesses')
          .select()
          .eq('user_id', user.id)
          .maybeSingle();

      if (response == null) {
        throw AppException.validation(
          message:
              'Business profile not found. Please complete business setup.',
        );
      }

      return BusinessProfile.fromJson(response);
    } catch (error, stackTrace) {
      throw ErrorHandler.toException(error, stackTrace);
    }
  }

  /// Updates business profile fields in Supabase.
  Future<BusinessProfile> updateBusinessProfile({
    required String name,
    required String email,
    required String phone,
    required String address,
    required String currency,
    File? logoFile,
  }) async {
    try {
      final user = _currentUser;
      if (user == null) {
        throw AppException.auth(
          message: 'You must be logged in to update business profile.',
        );
      }

      String? logoUrl;
      if (logoFile != null) {
        logoUrl = await _uploadLogoIfNeeded(logoFile, user.id);
      }

      final payload = <String, dynamic>{
        'user_id': user.id,
        'name': name.trim(),
        'email': email.trim(),
        'phone': phone.trim(),
        'address': address.trim(),
        'currency': currency.trim(),
      };

      if (logoUrl != null) {
        payload['logo_url'] = logoUrl;
      }

      final response = await _supabaseClient
          .from('businesses')
          .upsert(payload, onConflict: 'user_id')
          .select()
          .single();

      return BusinessProfile.fromJson(response);
    } catch (error, stackTrace) {
      throw ErrorHandler.toException(error, stackTrace);
    }
  }

  /// Updates only the business logo in Supabase Storage + `businesses` table.
  Future<BusinessProfile> updateBusinessLogo(File logoFile) async {
    try {
      final user = _currentUser;
      if (user == null) {
        throw AppException.auth(
          message: 'You must be logged in to update business logo.',
        );
      }

      final logoUrl = await _uploadLogoIfNeeded(logoFile, user.id);
      if (logoUrl == null) {
        throw AppException.validation(
          message: 'Please select a valid logo image.',
        );
      }

      final versionedLogoUrl = _versionedLogoUrl(logoUrl);

      final existing = await _supabaseClient
          .from('businesses')
          .select()
          .eq('user_id', user.id)
          .maybeSingle();

      final Map<String, dynamic> response;
      if (existing == null) {
        response = await _supabaseClient
            .from('businesses')
            .insert({
              'user_id': user.id,
              'name': 'My Business',
              'email': user.email ?? '',
              'phone': '',
              'address': '',
              'currency': 'PKR',
              'logo_url': versionedLogoUrl,
            })
            .select()
            .single();
      } else {
        response = await _supabaseClient
            .from('businesses')
            .update({'logo_url': versionedLogoUrl})
            .eq('user_id', user.id)
            .select()
            .single();
      }

      return BusinessProfile.fromJson(response);
    } catch (error, stackTrace) {
      throw ErrorHandler.toException(error, stackTrace);
    }
  }

  String _versionedLogoUrl(String logoUrl) {
    final uri = Uri.tryParse(logoUrl);
    if (uri == null) return logoUrl;
    final params = Map<String, String>.from(uri.queryParameters);
    params['v'] = DateTime.now().millisecondsSinceEpoch.toString();
    return uri.replace(queryParameters: params).toString();
  }
}
