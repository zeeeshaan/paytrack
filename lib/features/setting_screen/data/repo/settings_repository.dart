import 'dart:io';

import 'package:paytrack/core/config/supabase_client.dart';
import 'package:paytrack/core/helper/money_formatter.dart';
import 'package:paytrack/core/receipt_template/receipt_template_store.dart';
import 'package:paytrack/core/services/currency/currency_exchange_service.dart';
import 'package:paytrack/features/authentication/data/local/auth_preferences.dart';
import 'package:paytrack/features/authentication/data/models/user_profile.dart';
import 'package:paytrack/features/business_setup/data/models/business_profile.dart';
import 'package:paytrack/features/business_setup/data/repo/business_repository.dart';
import 'package:paytrack/features/receipt_screen/data/repo/receipt_repository.dart';
import 'package:paytrack/features/setting_screen/data/models/settings_data.dart';
import 'package:paytrack/features/setting_screen/data/models/update_business_request.dart';
import 'package:paytrack/features/setting_screen/data/models/update_profile_request.dart';
import 'package:paytrack/features/setting_screen/data/repo/profile_repository.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

/// Aggregates settings-related data operations for the settings feature.
class SettingsRepository {
  SettingsRepository({
    ProfileRepository? profileRepository,
    BusinessRepository? businessRepository,
    ReceiptRepository? receiptRepository,
    CurrencyExchangeService? currencyExchangeService,
    SupabaseClient? supabaseClient,
    AuthPreferences? authPreferences,
  })  : _profileRepository = profileRepository ?? ProfileRepository(),
        _businessRepository = businessRepository ?? BusinessRepository(),
        _receiptRepository = receiptRepository ?? ReceiptRepository(),
        _currencyExchangeService =
            currencyExchangeService ?? CurrencyExchangeService.instance,
        _supabaseClient = supabaseClient ?? AppSupabaseClient.instance,
        _authPreferences = authPreferences ?? AuthPreferences();

  final ProfileRepository _profileRepository;
  final BusinessRepository _businessRepository;
  final ReceiptRepository _receiptRepository;
  final CurrencyExchangeService _currencyExchangeService;
  final SupabaseClient _supabaseClient;
  final AuthPreferences _authPreferences;

  /// Loads profile, business, and stats. Uses parallel requests where possible.
  Future<SettingsData> loadSettings() async {
    final results = await Future.wait([
      _profileRepository.getProfile(),
      _safeGetBusiness(),
    ]);

    final profile = results[0] as UserProfile;
    final business = results[1] as BusinessProfile?;
    final currency = business?.currency ?? 'PKR';
    final stats = await _loadStats(currency);

    return SettingsData(
      profile: profile,
      business: business,
      receiptTemplate: ReceiptTemplateStore.instance.current,
      receiptsCount: stats.receiptsCount,
      clientsCount: stats.clientsCount,
      revenueAmount: stats.revenueAmount,
    );
  }

  /// Refreshes only the summary stats card (single lightweight query).
  Future<SettingsData> refreshStats(SettingsData current) async {
    final currency = current.business?.currency ?? 'PKR';
    final stats = await _loadStats(currency);

    return current.copyWith(
      receiptsCount: stats.receiptsCount,
      clientsCount: stats.clientsCount,
      revenueAmount: stats.revenueAmount,
    );
  }

  Future<BusinessProfile?> _safeGetBusiness() async {
    try {
      return await _businessRepository.getBusinessProfile();
    } catch (_) {
      return null;
    }
  }

  Future<({
    String receiptsCount,
    String clientsCount,
    String revenueAmount,
  })> _loadStats(String currency) async {
    try {
      final stats = await _receiptRepository.fetchSettingsStats();

      return (
        receiptsCount: stats.receiptCount.toString(),
        clientsCount: stats.clientCount.toString(),
        revenueAmount: MoneyFormatter.format(stats.revenue, currency),
      );
    } catch (_) {
      return (
        receiptsCount: '0',
        clientsCount: '0',
        revenueAmount: MoneyFormatter.format(0, currency),
      );
    }
  }

  Future<UserProfile> updateProfile(UpdateProfileRequest request) {
    return _profileRepository.updateProfile(request);
  }

  Future<BusinessProfile> updateBusiness(UpdateBusinessRequest request) async {
    BusinessProfile? current;
    try {
      current = await _businessRepository.getBusinessProfile();
    } catch (_) {
      current = null;
    }

    final oldCurrency = current?.currency.trim().toUpperCase() ?? '';
    final newCurrency = request.currency.trim().toUpperCase();

    if (current != null &&
        oldCurrency.isNotEmpty &&
        newCurrency.isNotEmpty &&
        oldCurrency != newCurrency) {
      final exchangeRate = await _currencyExchangeService.rate(
        from: oldCurrency,
        to: newCurrency,
      );
      await _receiptRepository.convertReceiptsCurrency(
        fromCurrency: oldCurrency,
        toCurrency: newCurrency,
        rate: exchangeRate,
      );
    }

    return _businessRepository.updateBusinessProfile(
      name: request.name,
      email: request.email,
      phone: request.phone,
      address: request.address,
      currency: request.currency,
      logoFile: request.logoFile,
    );
  }

  Future<BusinessProfile> updateBusinessLogo(File logoFile) {
    return _businessRepository.updateBusinessLogo(logoFile);
  }

  Future<void> logout() async {
    await _authPreferences.setRememberMe(false);
    await _authPreferences.clearSavedEmail();
    await _supabaseClient.auth.signOut();
  }
}
