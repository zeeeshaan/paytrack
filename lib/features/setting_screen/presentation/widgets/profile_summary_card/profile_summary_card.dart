import 'package:flutter/material.dart';
import 'package:paytrack/core/constants/app_color.dart';
import 'package:paytrack/core/constants/app_strings.dart';
import 'package:paytrack/core/constants/app_text.dart';
import 'package:paytrack/core/responsive/app_responsive.dart';

class SettingsProfileSummaryCard extends StatelessWidget {
  final String name;
  final String email;
  final String initials;
  final String receiptsCount;
  final String clientsCount;
  final String revenueAmount;
  final String businessName;

  const SettingsProfileSummaryCard({
    super.key,
    required this.name,
    required this.email,
    required this.initials,
    required this.receiptsCount,
    required this.clientsCount,
    required this.revenueAmount,
    required this.businessName,
  });

  @override
  Widget build(BuildContext context) {
    final sizes = ResponsiveSizes(context);

    return Container(
      width: double.infinity,
      decoration: BoxDecoration(
        color: AppColors.primaryDarkest,
        borderRadius: BorderRadius.circular(sizes.cardBorderRadius + 4),
        boxShadow: const [
          BoxShadow(
            color: AppColors.shadow,
            blurRadius: 20,
            offset: Offset(0, 8),
          ),
        ],
      ),
      child: Padding(
        padding: EdgeInsets.all(sizes.paddingLarge),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Container(
                  width: 64,
                  height: 64,
                  decoration: BoxDecoration(
                    color: AppColors.primaryDark,
                    borderRadius: BorderRadius.circular(18),
                    border: Border.all(
                      color: AppColors.white.withOpacity(0.2),
                    ),
                  ),
                  alignment: Alignment.center,
                  child: Text(
                    initials,
                    style: TextStyle(
                      color: AppColors.white,
                      fontSize: sizes.fontXLarge,
                      fontWeight: FontWeight.w800,
                    ),
                  ),
                ),
                SizedBox(width: sizes.paddingMedium),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      AppText(
                        name,
                        fontSize: sizes.fontLarge,
                        fontWeight: FontWeight.w700,
                        color: AppColors.white,
                      ),
                      SizedBox(height: sizes.paddingXSmall),
                      AppText(
                        email,
                        fontSize: sizes.fontSmall,
                        color: AppColors.white.withOpacity(0.8),
                      ),
                      SizedBox(height: sizes.paddingXSmall),
                      Container(
                        padding: EdgeInsets.symmetric(
                          horizontal: sizes.paddingSmall,
                          vertical: sizes.paddingXSmall,
                        ),
                        decoration: BoxDecoration(
                          color: AppColors.white.withOpacity(0.14),
                          borderRadius: BorderRadius.circular(999),
                        ),
                        child: AppText(
                          businessName,
                          fontSize: sizes.fontXSmall,
                          fontWeight: FontWeight.w600,
                          color: AppColors.white,
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ),
            SizedBox(height: sizes.paddingLarge),
            Container(
              width: double.infinity,
              padding: EdgeInsets.symmetric(vertical: sizes.paddingMedium),
              decoration: BoxDecoration(
                color: AppColors.primaryDark.withOpacity(0.45),
                borderRadius: BorderRadius.circular(sizes.cardBorderRadius),
                border: Border.all(color: AppColors.white.withOpacity(0.12)),
              ),
              child: Row(
                children: [
                  Expanded(
                    child: _SummaryStat(
                      value: receiptsCount,
                      label: AppStrings.settingsReceiptsLabel,
                    ),
                  ),
                  _divider(),
                  Expanded(
                    child: _SummaryStat(
                      value: clientsCount,
                      label: AppStrings.settingsClientsLabel,
                    ),
                  ),
                  _divider(),
                  Expanded(
                    child: _SummaryStat(
                      value: revenueAmount,
                      label: AppStrings.settingsRevenueLabel,
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _divider() {
    return Container(
      width: 1,
      height: 36,
      color: AppColors.white.withOpacity(0.15),
    );
  }
}

class _SummaryStat extends StatelessWidget {
  final String value;
  final String label;

  const _SummaryStat({required this.value, required this.label});

  @override
  Widget build(BuildContext context) {
    final sizes = ResponsiveSizes(context);

    return Column(
      children: [
        AppText(
          value,
          fontSize: sizes.fontMedium,
          fontWeight: FontWeight.w700,
          color: AppColors.white,
        ),
        SizedBox(height: sizes.paddingXSmall),
        AppText(
          label,
          fontSize: sizes.fontXSmall,
          color: AppColors.white.withOpacity(0.7),
          textAlign: TextAlign.center,
        ),
      ],
    );
  }
}
