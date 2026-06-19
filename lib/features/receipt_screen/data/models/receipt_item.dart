import 'package:flutter/material.dart';
import 'package:paytrack/core/constants/app_color.dart';
import 'package:paytrack/core/helper/money_formatter.dart';

enum ReceiptStatus { paid, pending }

class ReceiptLineItem {
  const ReceiptLineItem({
    required this.name,
    required this.amount,
    required this.amountValue,
    this.quantity = 1,
    this.unitPrice,
  });

  final String name;
  final String amount;
  final double amountValue;
  final int quantity;
  final double? unitPrice;

  factory ReceiptLineItem.fromJson(Map<String, dynamic> json, String currency) {
    final value = MoneyFormatter.parse(json['amount']);
    final qty = json['quantity'] as int? ?? 1;
    return ReceiptLineItem(
      name: json['name'] as String,
      quantity: qty,
      amount: MoneyFormatter.format(value, currency),
      amountValue: value,
      unitPrice: MoneyFormatter.parse(json['unit_price']),
    );
  }

  Map<String, dynamic> toJson() => {
        'name': name,
        'quantity': quantity,
        'unit_price': unitPrice ?? amountValue,
        'amount': amountValue,
      };
}

class ReceiptItem {
  const ReceiptItem({
    required this.id,
    required this.clientName,
    required this.clientEmail,
    required this.initials,
    required this.date,
    required this.currencyCode,
    required this.formattedAmount,
    required this.status,
    required this.avatarColor,
    required this.lineItems,
    required this.subtotal,
    required this.tax,
    required this.total,
    required this.businessName,
    required this.businessEmail,
    required this.totalAmount,
    required this.amountPaid,
    this.businessLogoUrl,
    this.dbId,
    this.notes,
    this.projectName,
  });

  final String id;
  final String? dbId;
  final String clientName;
  final String clientEmail;
  final String initials;
  final DateTime date;
  final String currencyCode;
  final String formattedAmount;
  final ReceiptStatus status;
  final Color avatarColor;
  final List<ReceiptLineItem> lineItems;
  final String subtotal;
  final String tax;
  final String total;
  final String businessName;
  final String businessEmail;
  final double totalAmount;
  final double amountPaid;
  final String? businessLogoUrl;
  final String? notes;
  final String? projectName;

  double get amountPending =>
      (totalAmount - amountPaid).clamp(0, double.infinity).toDouble();

  String get formattedAmountPaid =>
      MoneyFormatter.format(amountPaid, currencyCode);

  String get formattedAmountPending =>
      MoneyFormatter.format(amountPending, currencyCode);

  bool get isFullyPaid => amountPaid >= totalAmount;

  bool get isDraft => dbId == null;

  String get formattedReceiptNumber {
    if (isDraft) return '';
    return formatReceiptNumber(id);
  }

  static String formatReceiptNumber(String receiptNumber) {
    final trimmed = receiptNumber.trim();
    if (trimmed.isEmpty || trimmed == 'PREVIEW') return '';

    if (trimmed.startsWith('RP-')) {
      return '#${trimmed.substring(3)}';
    }

    return trimmed.startsWith('#') ? trimmed : '#$trimmed';
  }

  String get formattedDate {
    const months = [
      'Jan',
      'Feb',
      'Mar',
      'Apr',
      'May',
      'Jun',
      'Jul',
      'Aug',
      'Sep',
      'Oct',
      'Nov',
      'Dec',
    ];
    return '${months[date.month - 1]} ${date.day.toString().padLeft(2, '0')}, ${date.year}';
  }

  String get previewDate {
    const months = [
      'January',
      'February',
      'March',
      'April',
      'May',
      'June',
      'July',
      'August',
      'September',
      'October',
      'November',
      'December',
    ];
    return '${months[date.month - 1]} ${date.day}, ${date.year}';
  }

  String get dateWithCurrency => '$formattedDate · $currencyCode';

  static String initialsFrom(String name) {
    final parts = name.split(' ').where((w) => w.isNotEmpty);
    if (parts.isEmpty) return 'NA';
    return parts.map((w) => w[0]).take(2).join().toUpperCase();
  }

  bool matchesQuery(String query) {
    final normalized = query.trim().toLowerCase();
    if (normalized.isEmpty) return true;

    return clientName.toLowerCase().contains(normalized) ||
        id.toLowerCase().contains(normalized) ||
        currencyCode.toLowerCase().contains(normalized);
  }

  factory ReceiptItem.fromJson(Map<String, dynamic> json) {
    final currency = json['currency'] as String? ?? 'USD';
    final total = MoneyFormatter.parse(json['total_amount']);
    final paid = MoneyFormatter.parse(json['amount_paid']);
    final subtotal = MoneyFormatter.parse(json['subtotal']);
    final tax = MoneyFormatter.parse(json['tax']);
    final statusStr = json['status'] as String? ?? 'pending';
    final clientName = json['client_name'] as String;
    final lineItemsJson =
        (json['receipt_line_items'] as List?)?.cast<Map<String, dynamic>>() ??
            [];

    lineItemsJson.sort(
      (a, b) => (a['sort_order'] as int? ?? 0)
          .compareTo(b['sort_order'] as int? ?? 0),
    );

    return ReceiptItem(
      dbId: json['id'] as String?,
      id: json['receipt_number'] as String,
      clientName: clientName,
      clientEmail: json['client_email'] as String,
      initials: initialsFrom(clientName),
      date: DateTime.parse(json['receipt_date'] as String),
      currencyCode: currency,
      formattedAmount: MoneyFormatter.format(total, currency),
      status: statusStr == 'paid' ? ReceiptStatus.paid : ReceiptStatus.pending,
      avatarColor: AppColors.getCurrencyColor(currency),
      businessName: json['business_name'] as String,
      businessEmail: json['business_email'] as String,
      businessLogoUrl: json['business_logo_url'] as String?,
      notes: json['notes'] as String?,
      projectName: json['project_name'] as String?,
      totalAmount: total,
      amountPaid: paid,
      subtotal: MoneyFormatter.format(subtotal, currency),
      tax: MoneyFormatter.format(tax, currency),
      total: MoneyFormatter.format(total, currency),
      lineItems: lineItemsJson
          .map((item) => ReceiptLineItem.fromJson(item, currency))
          .toList(),
    );
  }
}

class ReceiptMockData {
  static final List<ReceiptItem> items = [
    ReceiptItem(
      id: 'RP-2041',
      clientName: 'Studio Mango',
      clientEmail: 'billing@studiomango.com',
      initials: 'SM',
      date: DateTime(2026, 6, 12),
      currencyCode: 'USD',
      formattedAmount: '\$2,400.00',
      status: ReceiptStatus.paid,
      avatarColor: AppColors.currencyUSD,
      businessName: 'Studio Aurora',
      businessEmail: 'hello@studioaurora.design',
      totalAmount: 2419.20,
      amountPaid: 2419.20,
      lineItems: const [
        ReceiptLineItem(
          name: 'Brand identity system',
          amount: '\$1,800.00',
          amountValue: 1800,
        ),
        ReceiptLineItem(
          name: 'Logo concept revisions',
          amount: '\$440.00',
          amountValue: 440,
        ),
      ],
      subtotal: '\$2,240.00',
      tax: '\$179.20',
      total: '\$2,419.20',
    ),
    ReceiptItem(
      id: 'RP-2038',
      clientName: 'Nordic Labs',
      clientEmail: 'finance@nordiclabs.io',
      initials: 'NL',
      date: DateTime(2026, 6, 10),
      currencyCode: 'EUR',
      formattedAmount: '€1,180.00',
      status: ReceiptStatus.paid,
      avatarColor: AppColors.currencyEUR,
      businessName: 'Studio Aurora',
      businessEmail: 'hello@studioaurora.design',
      totalAmount: 1274.40,
      amountPaid: 1274.40,
      lineItems: const [
        ReceiptLineItem(
          name: 'Product UI audit',
          amount: '€980.00',
          amountValue: 980,
        ),
        ReceiptLineItem(
          name: 'Design system update',
          amount: '€200.00',
          amountValue: 200,
        ),
      ],
      subtotal: '€1,180.00',
      tax: '€94.40',
      total: '€1,274.40',
    ),
    ReceiptItem(
      id: 'RP-2035',
      clientName: 'Hale & Co',
      clientEmail: 'accounts@haleco.com',
      initials: 'HC',
      date: DateTime(2026, 6, 8),
      currencyCode: 'GBP',
      formattedAmount: '£640.00',
      status: ReceiptStatus.pending,
      avatarColor: AppColors.currencyGBP,
      businessName: 'Studio Aurora',
      businessEmail: 'hello@studioaurora.design',
      totalAmount: 691.20,
      amountPaid: 0,
      lineItems: const [
        ReceiptLineItem(
          name: 'Website refresh',
          amount: '£640.00',
          amountValue: 640,
        ),
      ],
      subtotal: '£640.00',
      tax: '£51.20',
      total: '£691.20',
    ),
    ReceiptItem(
      id: 'RP-2032',
      clientName: 'Brightwave',
      clientEmail: 'hello@brightwave.co',
      initials: 'BW',
      date: DateTime(2026, 6, 5),
      currencyCode: 'USD',
      formattedAmount: '\$980.00',
      status: ReceiptStatus.paid,
      avatarColor: AppColors.currencyPKR,
      businessName: 'Studio Aurora',
      businessEmail: 'hello@studioaurora.design',
      totalAmount: 1058.40,
      amountPaid: 1058.40,
      lineItems: const [
        ReceiptLineItem(
          name: 'Social media kit',
          amount: '\$980.00',
          amountValue: 980,
        ),
      ],
      subtotal: '\$980.00',
      tax: '\$78.40',
      total: '\$1,058.40',
    ),
    ReceiptItem(
      id: 'RP-2029',
      clientName: 'Atlas Freight',
      clientEmail: 'billing@atlasfreight.ae',
      initials: 'AF',
      date: DateTime(2026, 6, 2),
      currencyCode: 'AED',
      formattedAmount: 'AED 3,200',
      status: ReceiptStatus.pending,
      avatarColor: AppColors.currencyAUD,
      businessName: 'Studio Aurora',
      businessEmail: 'hello@studioaurora.design',
      totalAmount: 3456,
      amountPaid: 1200,
      lineItems: const [
        ReceiptLineItem(
          name: 'Logistics dashboard',
          amount: 'AED 3,200',
          amountValue: 3200,
        ),
      ],
      subtotal: 'AED 3,200',
      tax: 'AED 256',
      total: 'AED 3,456',
    ),
    ReceiptItem(
      id: 'RP-2026',
      clientName: 'Vela Studio',
      clientEmail: 'studio@vela.design',
      initials: 'VS',
      date: DateTime(2026, 5, 29),
      currencyCode: 'USD',
      formattedAmount: '\$1,540.00',
      status: ReceiptStatus.paid,
      avatarColor: AppColors.currencyJPY,
      businessName: 'Studio Aurora',
      businessEmail: 'hello@studioaurora.design',
      totalAmount: 1663.20,
      amountPaid: 1663.20,
      lineItems: const [
        ReceiptLineItem(
          name: 'Motion graphics package',
          amount: '\$1,540.00',
          amountValue: 1540,
        ),
      ],
      subtotal: '\$1,540.00',
      tax: '\$123.20',
      total: '\$1,663.20',
    ),
  ];
}
