import 'package:paytrack/core/config/supabase_client.dart';
import 'package:paytrack/core/error/app_exception.dart';
import 'package:paytrack/core/error/error_handler.dart';
import 'package:paytrack/core/receipt_template/receipt_template.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

/// Stores default receipt design per user in Supabase `user_preferences`.
class UserPreferencesRepository {
  UserPreferencesRepository({SupabaseClient? supabaseClient})
      : _supabaseClient = supabaseClient ?? AppSupabaseClient.instance;

  final SupabaseClient _supabaseClient;

  User? get _currentUser => _supabaseClient.auth.currentUser;

  Future<ReceiptTemplate> getReceiptTemplate() async {
    try {
      final user = _currentUser;
      if (user == null) {
        return ReceiptTemplate.classic;
      }

      final response = await _supabaseClient
          .from('user_preferences')
          .select()
          .eq('user_id', user.id)
          .maybeSingle();

      if (response == null) {
        return ReceiptTemplate.classic;
      }

      return ReceiptTemplate.fromPreferencesJson(response);
    } catch (error, stackTrace) {
      if (_isMissingUserPreferencesTable(error)) {
        return ReceiptTemplate.classic;
      }
      throw ErrorHandler.toException(error, stackTrace);
    }
  }

  Future<ReceiptTemplate> saveReceiptTemplate(ReceiptTemplate template) async {
    try {
      final user = _currentUser;
      if (user == null) {
        throw AppException.auth(
          message: 'You must be logged in to save receipt design.',
        );
      }

      final payload = {
        'user_id': user.id,
        ...template.toPreferencesJson(),
      };

      final response = await _supabaseClient
          .from('user_preferences')
          .upsert(payload, onConflict: 'user_id')
          .select()
          .single();

      return ReceiptTemplate.fromPreferencesJson(response);
    } catch (error, stackTrace) {
      if (_isMissingUserPreferencesTable(error)) {
        throw AppException.database(
          message:
              'Receipt design storage is not set up. Add user_preferences table in Supabase SQL Editor.',
          code: 'PGRST205',
        );
      }
      throw ErrorHandler.toException(error, stackTrace);
    }
  }

  /// Supabase returns PGRST205 when the table has not been created yet.
  bool _isMissingUserPreferencesTable(Object error) {
    try {
      final dynamic dynamicError = error;
      final code = dynamicError.code?.toString();
      if (code == 'PGRST205') return true;
    } catch (_) {}

    final message = error.toString();
    return message.contains('PGRST205') ||
        message.contains('user_preferences') ||
        message.contains('Could not find the table');
  }
}
