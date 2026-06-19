import 'dart:convert';
import 'dart:io';

import 'package:paytrack/core/error/app_exception.dart';

/// Fetches live exchange rates and converts amounts between currencies.
class CurrencyExchangeService {
  CurrencyExchangeService._();

  static final CurrencyExchangeService instance = CurrencyExchangeService._();

  static const _baseUrl = 'https://open.er-api.com/v6/latest';

  final Map<String, Map<String, double>> _rateCache = {};

  /// Returns how many [to] units equal one [from] unit.
  Future<double> rate({required String from, required String to}) async {
    final source = from.trim().toUpperCase();
    final target = to.trim().toUpperCase();

    if (source == target) return 1;

    final cached = _rateCache[source]?[target];
    if (cached != null) return cached;

    final rates = await _fetchRates(source);
    final value = rates[target];
    if (value == null) {
      throw AppException.validation(
        message: 'Exchange rate not available for $source → $target.',
      );
    }

    _rateCache[source] ??= {};
    _rateCache[source]![target] = value;
    return value;
  }

  double convert(double amount, double rate) {
    return double.parse((amount * rate).toStringAsFixed(2));
  }

  Future<Map<String, double>> _fetchRates(String baseCode) async {
    final uri = Uri.parse('$_baseUrl/$baseCode');
    final client = HttpClient();

    try {
      final request = await client.getUrl(uri);
      final response = await request.close();
      if (response.statusCode != 200) {
        throw AppException.network(
          message: 'Could not fetch exchange rates. Check your connection.',
        );
      }

      final body = await response.transform(utf8.decoder).join();
      final json = jsonDecode(body) as Map<String, dynamic>;

      if (json['result'] != 'success') {
        throw AppException.network(
          message: 'Exchange rate service is unavailable right now.',
        );
      }

      final rawRates = json['rates'] as Map<String, dynamic>? ?? {};
      return rawRates.map(
        (key, value) => MapEntry(key, (value as num).toDouble()),
      );
    } on AppException {
      rethrow;
    } catch (_) {
      throw AppException.network(
        message: 'Could not fetch exchange rates. Check your connection.',
      );
    } finally {
      client.close();
    }
  }
}
