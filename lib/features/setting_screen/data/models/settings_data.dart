import 'package:equatable/equatable.dart';
import 'package:paytrack/core/receipt_template/receipt_template.dart';
import 'package:paytrack/features/authentication/data/models/user_profile.dart';
import 'package:paytrack/features/business_setup/data/models/business_profile.dart';

/// Combined settings data shown on the settings screen.
class SettingsData extends Equatable {
  const SettingsData({
    required this.profile,
    required this.business,
    required this.receiptTemplate,
    this.receiptsCount = '0',
    this.clientsCount = '0',
    this.revenueAmount = 'Rs 0.00',
  });

  final UserProfile profile;
  final BusinessProfile? business;
  final ReceiptTemplate receiptTemplate;
  final String receiptsCount;
  final String clientsCount;
  final String revenueAmount;

  String get initials {
    final parts = profile.fullName
        .trim()
        .split(RegExp(r'\s+'))
        .where((part) => part.isNotEmpty)
        .toList();

    if (parts.isEmpty) return 'PT';
    if (parts.length >= 2) {
      return '${parts[0][0]}${parts[1][0]}'.toUpperCase();
    }
    return parts.first[0].toUpperCase();
  }

  SettingsData copyWith({
    UserProfile? profile,
    BusinessProfile? business,
    ReceiptTemplate? receiptTemplate,
    String? receiptsCount,
    String? clientsCount,
    String? revenueAmount,
  }) {
    return SettingsData(
      profile: profile ?? this.profile,
      business: business ?? this.business,
      receiptTemplate: receiptTemplate ?? this.receiptTemplate,
      receiptsCount: receiptsCount ?? this.receiptsCount,
      clientsCount: clientsCount ?? this.clientsCount,
      revenueAmount: revenueAmount ?? this.revenueAmount,
    );
  }

  @override
  List<Object?> get props => [
        profile,
        business,
        receiptTemplate,
        receiptsCount,
        clientsCount,
        revenueAmount,
      ];
}
