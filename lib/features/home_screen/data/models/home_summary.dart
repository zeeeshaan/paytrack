import 'package:equatable/equatable.dart';
import 'package:paytrack/features/receipt_screen/data/models/receipt_item.dart';

class HomeSummary extends Equatable {
  const HomeSummary({
    required this.userName,
    required this.userInitials,
    required this.currencyCode,
    required this.receivedThisMonth,
    required this.pendingTotal,
    required this.recentReceipts,
  });

  final String userName;
  final String userInitials;
  final String currencyCode;
  final double receivedThisMonth;
  final double pendingTotal;
  final List<ReceiptItem> recentReceipts;

  static const empty = HomeSummary(
    userName: '',
    userInitials: 'NA',
    currencyCode: 'USD',
    receivedThisMonth: 0,
    pendingTotal: 0,
    recentReceipts: [],
  );

  HomeSummary copyWith({
    String? userName,
    String? userInitials,
    String? currencyCode,
    double? receivedThisMonth,
    double? pendingTotal,
    List<ReceiptItem>? recentReceipts,
  }) {
    return HomeSummary(
      userName: userName ?? this.userName,
      userInitials: userInitials ?? this.userInitials,
      currencyCode: currencyCode ?? this.currencyCode,
      receivedThisMonth: receivedThisMonth ?? this.receivedThisMonth,
      pendingTotal: pendingTotal ?? this.pendingTotal,
      recentReceipts: recentReceipts ?? this.recentReceipts,
    );
  }

  @override
  List<Object?> get props => [
        userName,
        userInitials,
        currencyCode,
        receivedThisMonth,
        pendingTotal,
        recentReceipts,
      ];
}
