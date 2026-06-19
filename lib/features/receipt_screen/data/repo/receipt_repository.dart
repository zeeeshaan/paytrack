import 'package:paytrack/core/config/supabase_client.dart';
import 'package:paytrack/core/error/app_exception.dart';
import 'package:paytrack/core/error/error_handler.dart';
import 'package:paytrack/core/helper/money_formatter.dart';
import 'package:paytrack/features/receipt_screen/data/models/create_receipt_request.dart';
import 'package:paytrack/features/receipt_screen/data/models/receipt_item.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

class ReceiptRepository {
  ReceiptRepository({SupabaseClient? supabaseClient})
      : _supabaseClient = supabaseClient ?? AppSupabaseClient.instance;

  final SupabaseClient _supabaseClient;

  User? get _currentUser => _supabaseClient.auth.currentUser;

  static const _receiptSelect =
      '*, receipt_line_items(id, name, quantity, unit_price, amount, sort_order)';

  Future<ReceiptItem> createReceipt(CreateReceiptRequest request) async {
    try {
      final user = _currentUser;
      if (user == null) {
        throw AppException.auth(
          message: 'You must be logged in to save a receipt.',
        );
      }

      final receiptNumber = _generateReceiptNumber();
      final amountPaid = request.amountPaid.clamp(0, request.totalAmount);
      final status = amountPaid >= request.totalAmount ? 'paid' : 'pending';

      final receiptPayload = {
        'user_id': user.id,
        'receipt_number': receiptNumber,
        'client_name': request.clientName.trim(),
        'client_email': request.clientEmail.trim(),
        'currency': request.currencyCode,
        'subtotal': request.subtotal,
        'tax': request.tax,
        'total_amount': request.totalAmount,
        'amount_paid': amountPaid,
        'status': status,
        'receipt_date': request.receiptDate.toIso8601String().split('T').first,
        'business_name': request.businessName.trim(),
        'business_email': request.businessEmail.trim(),
        'business_logo_url': request.businessLogoUrl,
        if (request.notes != null && request.notes!.trim().isNotEmpty)
          'notes': request.notes!.trim(),
        if (request.projectName != null && request.projectName!.trim().isNotEmpty)
          'project_name': request.projectName!.trim(),
      };

      final receiptRow = await _supabaseClient
          .from('receipts')
          .insert(receiptPayload)
          .select()
          .single();

      final receiptId = receiptRow['id'] as String;
      final lineItemsPayload = request.lineItems
          .asMap()
          .entries
          .map(
            (entry) => {
              'receipt_id': receiptId,
              'name': entry.value.name,
              'quantity': entry.value.quantity,
              'unit_price': entry.value.unitPrice ?? entry.value.amountValue,
              'amount': entry.value.amountValue,
              'sort_order': entry.key,
            },
          )
          .toList();

      if (lineItemsPayload.isNotEmpty) {
        await _supabaseClient.from('receipt_line_items').insert(lineItemsPayload);
      }

      final saved = await _supabaseClient
          .from('receipts')
          .select(_receiptSelect)
          .eq('id', receiptId)
          .single();

      return ReceiptItem.fromJson(saved);
    } catch (error, stackTrace) {
      throw ErrorHandler.toException(error, stackTrace);
    }
  }

  Future<List<ReceiptItem>> fetchReceipts({int? limit}) async {
    try {
      final user = _currentUser;
      if (user == null) {
        throw AppException.auth(
          message: 'You must be logged in to view receipts.',
        );
      }

      var query = _supabaseClient
          .from('receipts')
          .select(_receiptSelect)
          .eq('user_id', user.id)
          .order('created_at', ascending: false);

      if (limit != null) {
        query = query.limit(limit);
      }

      final rows = await query;
      return (rows as List)
          .cast<Map<String, dynamic>>()
          .map(ReceiptItem.fromJson)
          .toList();
    } catch (error, stackTrace) {
      throw ErrorHandler.toException(error, stackTrace);
    }
  }

  Future<double> sumReceivedThisMonth() async {
    try {
      final user = _currentUser;
      if (user == null) return 0;

      final now = DateTime.now();
      final monthStart = DateTime(now.year, now.month, 1);
      final monthEnd = DateTime(now.year, now.month + 1, 0);

      final rows = await _supabaseClient
          .from('receipts')
          .select('amount_paid')
          .eq('user_id', user.id)
          .gte('receipt_date', monthStart.toIso8601String().split('T').first)
          .lte('receipt_date', monthEnd.toIso8601String().split('T').first);

      return (rows as List).fold<double>(
        0,
        (sum, row) => sum + MoneyFormatter.parse(row['amount_paid']),
      );
    } catch (_) {
      return 0;
    }
  }

  Future<({int receiptCount, int clientCount, double revenue})>
      fetchSettingsStats() async {
    try {
      final user = _currentUser;
      if (user == null) {
        return (receiptCount: 0, clientCount: 0, revenue: 0.0);
      }

      final rows = await _supabaseClient
          .from('receipts')
          .select('client_name, amount_paid')
          .eq('user_id', user.id);

      final list = rows as List;
      final clients = <String>{};
      var revenue = 0.0;

      for (final row in list) {
        final name = (row['client_name'] as String?)?.trim() ?? '';
        if (name.isNotEmpty) clients.add(name);
        revenue += MoneyFormatter.parse(row['amount_paid']);
      }

      return (
        receiptCount: list.length,
        clientCount: clients.length,
        revenue: revenue,
      );
    } catch (_) {
      return (receiptCount: 0, clientCount: 0, revenue: 0.0);
    }
  }

  Future<int> countReceipts() async {
    try {
      final user = _currentUser;
      if (user == null) return 0;

      final rows = await _supabaseClient
          .from('receipts')
          .select('id')
          .eq('user_id', user.id);

      return (rows as List).length;
    } catch (_) {
      return 0;
    }
  }

  Future<int> countUniqueClients() async {
    try {
      final user = _currentUser;
      if (user == null) return 0;

      final rows = await _supabaseClient
          .from('receipts')
          .select('client_name')
          .eq('user_id', user.id);

      final names = (rows as List)
          .map((row) => (row['client_name'] as String?)?.trim() ?? '')
          .where((name) => name.isNotEmpty)
          .toSet();

      return names.length;
    } catch (_) {
      return 0;
    }
  }

  Future<double> sumTotalRevenue() async {
    try {
      final user = _currentUser;
      if (user == null) return 0;

      final rows = await _supabaseClient
          .from('receipts')
          .select('amount_paid')
          .eq('user_id', user.id);

      return (rows as List).fold<double>(
        0,
        (sum, row) => sum + MoneyFormatter.parse(row['amount_paid']),
      );
    } catch (_) {
      return 0;
    }
  }

  /// Converts all receipts stored in [fromCurrency] to [toCurrency].
  Future<void> convertReceiptsCurrency({
    required String fromCurrency,
    required String toCurrency,
    required double rate,
  }) async {
    try {
      final user = _currentUser;
      if (user == null) return;

      final from = fromCurrency.trim().toUpperCase();
      final to = toCurrency.trim().toUpperCase();
      if (from == to || rate <= 0) return;

      final rows = await _supabaseClient
          .from('receipts')
          .select('id, subtotal, tax, total_amount, amount_paid')
          .eq('user_id', user.id)
          .eq('currency', from);

      for (final row in rows as List) {
        final receiptId = row['id'] as String;
        final subtotal = _roundAmount(MoneyFormatter.parse(row['subtotal']) * rate);
        final tax = _roundAmount(MoneyFormatter.parse(row['tax']) * rate);
        final total = _roundAmount(MoneyFormatter.parse(row['total_amount']) * rate);
        final paid = _roundAmount(MoneyFormatter.parse(row['amount_paid']) * rate);
        final status = paid >= total ? 'paid' : 'pending';

        await _supabaseClient.from('receipts').update({
          'currency': to,
          'subtotal': subtotal,
          'tax': tax,
          'total_amount': total,
          'amount_paid': paid,
          'status': status,
        }).eq('id', receiptId);

        final lineItems = await _supabaseClient
            .from('receipt_line_items')
            .select('id, unit_price, amount')
            .eq('receipt_id', receiptId);

        for (final item in lineItems as List) {
          await _supabaseClient.from('receipt_line_items').update({
            'unit_price':
                _roundAmount(MoneyFormatter.parse(item['unit_price']) * rate),
            'amount': _roundAmount(MoneyFormatter.parse(item['amount']) * rate),
          }).eq('id', item['id']);
        }
      }
    } catch (error, stackTrace) {
      throw ErrorHandler.toException(error, stackTrace);
    }
  }

  double _roundAmount(double value) =>
      double.parse(value.toStringAsFixed(2));

  Future<double> sumPendingTotal() async {
    try {
      final user = _currentUser;
      if (user == null) return 0;

      final rows = await _supabaseClient
          .from('receipts')
          .select('total_amount, amount_paid')
          .eq('user_id', user.id);

      return (rows as List).fold<double>(0, (sum, row) {
        final total = MoneyFormatter.parse(row['total_amount']);
        final paid = MoneyFormatter.parse(row['amount_paid']);
        return sum + (total - paid).clamp(0, double.infinity);
      });
    } catch (_) {
      return 0;
    }
  }

  String _generateReceiptNumber() {
    final now = DateTime.now();
    final month = now.month.toString().padLeft(2, '0');
    final day = now.day.toString().padLeft(2, '0');
    final sequence = (now.millisecondsSinceEpoch % 9999).toString().padLeft(4, '0');
    return 'RP-$month$day-$sequence';
  }
}
