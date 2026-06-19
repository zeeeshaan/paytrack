import 'package:flutter/foundation.dart';
import 'package:paytrack/features/business_setup/data/models/business_profile.dart';

/// App-wide business settings (currency, etc.) loaded from Supabase.
class BusinessSettingsStore extends ChangeNotifier {
  BusinessSettingsStore._();

  static final BusinessSettingsStore instance = BusinessSettingsStore._();

  String _currencyCode = 'PKR';

  String get currencyCode => _currencyCode;

  void apply(BusinessProfile profile) {
    setCurrency(profile.currency);
  }

  void setCurrency(String code) {
    final trimmed = code.trim().toUpperCase();
    if (trimmed.isEmpty) return;
    if (_currencyCode == trimmed) return;
    _currencyCode = trimmed;
    notifyListeners();
  }
}
