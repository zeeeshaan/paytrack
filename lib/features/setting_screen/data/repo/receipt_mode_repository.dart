import 'package:paytrack/core/config/supabase_client.dart';
import 'package:paytrack/core/error/app_exception.dart';
import 'package:paytrack/core/error/error_handler.dart';
import 'package:paytrack/core/receipt_mode/receipt_mode.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

class ReceiptModeRepository {
  ReceiptModeRepository({SupabaseClient? supabaseClient})
      : _supabaseClient = supabaseClient ?? AppSupabaseClient.instance;

  final SupabaseClient _supabaseClient;

  User? get _currentUser => _supabaseClient.auth.currentUser;

  Future<ReceiptMode?> getReceiptMode() async {
    try {
      final user = _currentUser;
      if (user == null) return null;

      final response = await _supabaseClient
          .from('user_preferences')
          .select('receipt_mode')
          .eq('user_id', user.id)
          .maybeSingle();

      if (response == null) return null;
      return ReceiptMode.fromStorage(response['receipt_mode'] as String?);
    } catch (error, stackTrace) {
      if (_isMissingColumnOrTable(error)) return null;
      throw ErrorHandler.toException(error, stackTrace);
    }
  }

  Future<ReceiptMode> saveReceiptMode(ReceiptMode mode) async {
    try {
      final user = _currentUser;
      if (user == null) {
        throw AppException.auth(
          message: 'You must be logged in to save receipt type.',
        );
      }

      final response = await _supabaseClient
          .from('user_preferences')
          .upsert(
            {
              'user_id': user.id,
              'receipt_mode': mode.storageValue,
            },
            onConflict: 'user_id',
          )
          .select('receipt_mode')
          .single();

      return ReceiptMode.fromStorage(response['receipt_mode'] as String?) ??
          mode;
    } catch (error, stackTrace) {
      if (_isMissingColumnOrTable(error)) {
        throw AppException.database(
          message:
              'Receipt type storage is not set up. Run receipt_mode migration in Supabase.',
          code: 'PGRST205',
        );
      }
      throw ErrorHandler.toException(error, stackTrace);
    }
  }

  bool _isMissingColumnOrTable(Object error) {
    final message = error.toString();
    return message.contains('PGRST205') ||
        message.contains('receipt_mode') ||
        message.contains('user_preferences') ||
        message.contains('Could not find');
  }
}
