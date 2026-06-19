import 'package:flutter/material.dart';
import 'package:paytrack/core/constants/app_color.dart';
import 'package:paytrack/core/constants/app_strings.dart';
import 'package:paytrack/core/constants/app_text.dart';
import 'package:paytrack/core/responsive/app_responsive.dart';
import 'package:paytrack/features/receipt_screen/data/models/receipt_item.dart';

class ReceiptTile extends StatelessWidget {
  final ReceiptItem receipt;
  final VoidCallback? onTap;

  const ReceiptTile({super.key, required this.receipt, this.onTap});

  @override
  Widget build(BuildContext context) {
    final sizes = ResponsiveSizes(context);
    final isPaid = receipt.isFullyPaid;
    final statusColor = isPaid ? AppColors.success : AppColors.warning;
    final statusText = isPaid
        ? AppStrings.paidStatus
        : AppStrings.pendingStatus;
    final displayAmount = isPaid
        ? receipt.formattedAmount
        : receipt.formattedAmountPending;

    return Material(
      color: Colors.transparent,
      child: InkWell(
        onTap: onTap,
        child: Padding(
          padding: EdgeInsets.symmetric(
            horizontal: sizes.paddingMedium,
            vertical: sizes.paddingMedium,
          ),
          child: Row(
            children: [
              Container(
                width: 48,
                height: 48,
                decoration: BoxDecoration(
                  color: receipt.avatarColor,
                  borderRadius: BorderRadius.circular(12),
                ),
                alignment: Alignment.center,
                child: Text(
                  receipt.initials,
                  style: TextStyle(
                    color: AppColors.white,
                    fontSize: sizes.fontSmall,
                    fontWeight: FontWeight.w700,
                    letterSpacing: 0.5,
                  ),
                ),
              ),
              SizedBox(width: sizes.paddingMedium),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    AppText(
                      receipt.clientName,
                      fontSize: sizes.fontRegular,
                      fontWeight: FontWeight.w600,
                      color: AppColors.darkText,
                    ),
                    SizedBox(height: sizes.paddingXSmall),
                    AppText(
                      receipt.dateWithCurrency,
                      fontSize: sizes.fontSmall,
                      color: AppColors.darkGray,
                    ),
                  ],
                ),
              ),
              Column(
                crossAxisAlignment: CrossAxisAlignment.end,
                children: [
                  AppText(
                    displayAmount,
                    fontSize: sizes.fontRegular,
                    fontWeight: FontWeight.w700,
                    color: AppColors.darkText,
                  ),
                  SizedBox(height: sizes.paddingXSmall),
                  Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Container(
                        width: 7,
                        height: 7,
                        decoration: BoxDecoration(
                          color: statusColor,
                          shape: BoxShape.circle,
                        ),
                      ),
                      SizedBox(width: sizes.paddingXSmall),
                      AppText(
                        statusText,
                        fontSize: sizes.fontSmall,
                        fontWeight: FontWeight.w500,
                        color: statusColor,
                      ),
                    ],
                  ),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }
}
