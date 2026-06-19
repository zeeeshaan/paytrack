import 'package:flutter/material.dart';
import 'package:paytrack/core/constants/app_color.dart';
import 'package:paytrack/core/constants/app_strings.dart';
import 'package:paytrack/core/constants/app_text.dart';
import 'package:paytrack/core/helper/money_formatter.dart';
import 'package:paytrack/core/responsive/app_responsive.dart';
import 'package:paytrack/features/business_setup/data/models/business_profile.dart';
import 'package:paytrack/features/receipt_screen/data/models/create_receipt_request.dart';
import 'package:paytrack/features/receipt_screen/data/models/receipt_item.dart';
import 'package:paytrack/features/receipt_screen/domain/create_receipt_bloc/create_receipt_state.dart';
import 'package:paytrack/features/receipt_screen/presentation/page/receipt_preview_screen.dart';

class CreateReceiptFormHelper {
  const CreateReceiptFormHelper._();

  static DateTime parseReceiptDate(String text) {
    final parts = text.split('/');
    if (parts.length == 3) {
      final month = int.tryParse(parts[0]);
      final day = int.tryParse(parts[1]);
      final year = int.tryParse(parts[2]);
      if (month != null && day != null && year != null) {
        return DateTime(year, month, day);
      }
    }
    return DateTime.now();
  }

  static String formatDate(DateTime date) {
    return '${date.month.toString().padLeft(2, '0')}/'
        '${date.day.toString().padLeft(2, '0')}/'
        '${date.year}';
  }

  static String currencyCode(CreateReceiptState state) => state.business!.currency;

  static String formatMoney(double value, String currency) =>
      MoneyFormatter.format(value, currency);

  static ReceiptItem buildPreview({
    required CreateReceiptState blocState,
    required String clientName,
    required String clientEmail,
    required DateTime date,
    required List<ReceiptLineItem> lineItems,
    required double subtotal,
    required double tax,
    required double total,
    required double amountPaid,
    String? notes,
    String? projectName,
  }) {
    final business = blocState.business!;
    final currency = business.currency;
    final status = amountPaid >= total
        ? ReceiptStatus.paid
        : ReceiptStatus.pending;

    return ReceiptItem(
      id: 'PREVIEW',
      clientName: clientName,
      clientEmail: clientEmail,
      initials: ReceiptItem.initialsFrom(clientName),
      date: date,
      currencyCode: currency,
      formattedAmount: formatMoney(total, currency),
      status: status,
      avatarColor: AppColors.getCurrencyColor(currency),
      businessName: business.name,
      businessEmail: business.email,
      businessLogoUrl: business.logoUrl,
      totalAmount: total,
      amountPaid: amountPaid,
      lineItems: lineItems,
      subtotal: formatMoney(subtotal, currency),
      tax: formatMoney(tax, currency),
      total: formatMoney(total, currency),
      notes: notes,
      projectName: projectName,
    );
  }

  static Future<void> openPreview(
    BuildContext context,
    ReceiptItem receipt, {
    VoidCallback? onReceiptSaved,
  }) async {
    final saved = await Navigator.of(context).push<bool>(
      MaterialPageRoute(
        builder: (_) => ReceiptPreviewScreen(
          receipt: receipt,
          onReceiptSaved: onReceiptSaved,
        ),
      ),
    );
    if (saved == true && context.mounted) {
      Navigator.of(context).pop(true);
    }
  }

  static CreateReceiptRequest buildRequest({
    required BusinessProfile business,
    required String clientName,
    required String clientEmail,
    required DateTime receiptDate,
    required List<ReceiptLineItem> lineItems,
    required double subtotal,
    required double tax,
    required double totalAmount,
    required double amountPaid,
    String? notes,
    String? projectName,
  }) {
    return CreateReceiptRequest(
      clientName: clientName,
      clientEmail: clientEmail,
      receiptDate: receiptDate,
      currencyCode: business.currency,
      subtotal: subtotal,
      tax: tax,
      totalAmount: totalAmount,
      amountPaid: amountPaid,
      lineItems: lineItems,
      businessName: business.name,
      businessEmail: business.email,
      businessLogoUrl: business.logoUrl,
      notes: notes,
      projectName: projectName,
    );
  }

  static Widget businessBanner(
    ResponsiveSizes sizes,
    BusinessProfile business,
  ) {
    return Container(
      width: double.infinity,
      padding: EdgeInsets.all(sizes.paddingMedium),
      decoration: BoxDecoration(
        color: AppColors.primaryBlue.withOpacity(0.08),
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: AppColors.primaryBlue.withOpacity(0.2)),
      ),
      child: Row(
        children: [
          Icon(Icons.business_rounded, color: AppColors.primaryBlue),
          SizedBox(width: sizes.paddingSmall),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  business.name,
                  style: TextStyle(
                    fontWeight: FontWeight.w700,
                    fontSize: sizes.fontRegular,
                    color: AppColors.darkText,
                  ),
                ),
                Text(
                  AppStrings.receiptFromBusinessHint,
                  style: TextStyle(
                    fontSize: sizes.fontXSmall,
                    color: AppColors.darkGray,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  static Widget currencyRow(ResponsiveSizes sizes, String currency) {
    final symbol = MoneyFormatter.currencySymbols[currency] ?? currency;
    return Row(
      children: [
        AppText(
          '${AppStrings.currencyLabel}: $currency ($symbol)',
          fontSize: sizes.fontSmall,
          color: AppColors.darkGray,
        ),
      ],
    );
  }
}
