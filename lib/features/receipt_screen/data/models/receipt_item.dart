import 'package:flutter/material.dart';
import 'package:paytrack/core/constants/app_color.dart';

enum ReceiptStatus { paid, pending }

class ReceiptLineItem {
  const ReceiptLineItem({
    required this.name,
    required this.quantity,
    required this.amount,
  });

  final String name;
  final int quantity;
  final String amount;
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
  });

  final String id;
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

  bool matchesQuery(String query) {
    final normalized = query.trim().toLowerCase();
    if (normalized.isEmpty) return true;

    return clientName.toLowerCase().contains(normalized) ||
        id.toLowerCase().contains(normalized) ||
        currencyCode.toLowerCase().contains(normalized);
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
      lineItems: const [
        ReceiptLineItem(
          name: 'Brand identity system',
          quantity: 1,
          amount: '\$1,800.00',
        ),
        ReceiptLineItem(
          name: 'Logo concept revisions',
          quantity: 2,
          amount: '\$440.00',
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
      lineItems: const [
        ReceiptLineItem(
          name: 'Product UI audit',
          quantity: 1,
          amount: '€980.00',
        ),
        ReceiptLineItem(
          name: 'Design system update',
          quantity: 1,
          amount: '€200.00',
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
      lineItems: const [
        ReceiptLineItem(
          name: 'Website refresh',
          quantity: 1,
          amount: '£640.00',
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
      lineItems: const [
        ReceiptLineItem(
          name: 'Social media kit',
          quantity: 1,
          amount: '\$980.00',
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
      lineItems: const [
        ReceiptLineItem(
          name: 'Logistics dashboard',
          quantity: 1,
          amount: 'AED 3,200',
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
      lineItems: const [
        ReceiptLineItem(
          name: 'Motion graphics package',
          quantity: 1,
          amount: '\$1,540.00',
        ),
      ],
      subtotal: '\$1,540.00',
      tax: '\$123.20',
      total: '\$1,663.20',
    ),
  ];
}
