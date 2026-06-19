import 'package:equatable/equatable.dart';
import 'package:paytrack/features/receipt_screen/data/models/receipt_item.dart';

class CreateReceiptRequest extends Equatable {
  const CreateReceiptRequest({
    required this.clientName,
    required this.clientEmail,
    required this.receiptDate,
    required this.currencyCode,
    required this.subtotal,
    required this.tax,
    required this.totalAmount,
    required this.amountPaid,
    required this.lineItems,
    required this.businessName,
    required this.businessEmail,
    this.businessLogoUrl,
    this.notes,
    this.projectName,
  });

  final String clientName;
  final String clientEmail;
  final DateTime receiptDate;
  final String currencyCode;
  final double subtotal;
  final double tax;
  final double totalAmount;
  final double amountPaid;
  final List<ReceiptLineItem> lineItems;
  final String businessName;
  final String businessEmail;
  final String? businessLogoUrl;
  final String? notes;
  final String? projectName;

  factory CreateReceiptRequest.fromReceiptItem(ReceiptItem item) {
    final subtotal = item.lineItems.fold<double>(
      0,
      (sum, line) => sum + line.amountValue,
    );
    final tax = (item.totalAmount - subtotal).clamp(0, double.infinity).toDouble();

    return CreateReceiptRequest(
      clientName: item.clientName,
      clientEmail: item.clientEmail,
      receiptDate: item.date,
      currencyCode: item.currencyCode,
      subtotal: subtotal,
      tax: tax,
      totalAmount: item.totalAmount,
      amountPaid: item.amountPaid,
      lineItems: item.lineItems,
      businessName: item.businessName,
      businessEmail: item.businessEmail,
      businessLogoUrl: item.businessLogoUrl,
      notes: item.notes,
      projectName: item.projectName,
    );
  }

  @override
  List<Object?> get props => [
        clientName,
        clientEmail,
        receiptDate,
        currencyCode,
        subtotal,
        tax,
        totalAmount,
        amountPaid,
        lineItems,
        businessName,
        businessEmail,
        businessLogoUrl,
        notes,
        projectName,
      ];
}
