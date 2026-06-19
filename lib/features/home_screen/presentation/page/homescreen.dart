import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:paytrack/core/business/business_settings_store.dart';
import 'package:paytrack/core/constants/app_color.dart';
import 'package:paytrack/core/constants/app_strings.dart';
import 'package:paytrack/core/constants/app_text.dart';
import 'package:paytrack/core/helper/money_formatter.dart';
import 'package:paytrack/core/responsive/app_responsive.dart';
import 'package:paytrack/features/home_screen/domain/home_bloc/home_bloc.dart';
import 'package:paytrack/features/home_screen/domain/home_bloc/home_state.dart';
import 'package:paytrack/features/receipt_screen/presentation/page/create_receipt_screen.dart';
import 'package:paytrack/features/receipt_screen/presentation/page/receipt_preview_screen.dart';
import 'package:paytrack/features/receipt_screen/presentation/widgets/receipt_tile/receipt_tile.dart';

class Homescreen extends StatelessWidget {
  final VoidCallback? onViewAllReceipts;
  final VoidCallback? onReceiptSaved;

  const Homescreen({
    super.key,
    this.onViewAllReceipts,
    this.onReceiptSaved,
  });

  @override
  Widget build(BuildContext context) {
    final sizes = ResponsiveSizes(context);

    return AnnotatedRegion<SystemUiOverlayStyle>(
      value: SystemUiOverlayStyle.light,
      child: Scaffold(
        backgroundColor: AppColors.lightGray,
        body: ListenableBuilder(
          listenable: BusinessSettingsStore.instance,
          builder: (context, _) {
            return BlocBuilder<HomeBloc, HomeState>(
              builder: (context, state) {
                final summary = state.summary;
                final currency = BusinessSettingsStore.instance.currencyCode;
                final receivedFormatted = MoneyFormatter.format(
                  summary.receivedThisMonth,
                  currency,
                );
                final pendingFormatted = MoneyFormatter.format(
                  summary.pendingTotal,
                  currency,
                );
                final recentReceipts = summary.recentReceipts;

                return SingleChildScrollView(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  _HomeHeader(
                    sizes: sizes,
                    userName: summary.userName,
                    userInitials: summary.userInitials,
                    receivedAmount: receivedFormatted,
                    isLoading: state.status == HomeStatus.loading &&
                        summary.userName.isEmpty,
                  ),
                  Transform.translate(
                    offset: const Offset(0, -32),
                    child: Padding(
                      padding: EdgeInsets.symmetric(
                        horizontal: sizes.paddingMedium,
                      ),
                      child: _SummaryCardsRow(
                        receivedAmount: receivedFormatted,
                        pendingAmount: pendingFormatted,
                      ),
                    ),
                  ),
                  SizedBox(height: sizes.paddingMedium),
                  Padding(
                    padding: EdgeInsets.fromLTRB(
                      sizes.paddingMedium,
                      0,
                      sizes.paddingMedium,
                      sizes.paddingMedium,
                    ),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        AppText(
                          AppStrings.quickActions,
                          fontSize: sizes.fontMedium,
                          fontWeight: FontWeight.w700,
                          color: AppColors.darkText,
                        ),
                        SizedBox(height: sizes.paddingMedium),
                        Row(
                          children: [
                            Expanded(
                              child: _QuickActionButton(
                                label: AppStrings.newReceipt,
                                icon: Icons.add_rounded,
                                color: AppColors.primaryBlue,
                                onTap: () async {
                                  final saved = await Navigator.of(context).push(
                                    MaterialPageRoute(
                                      builder: (_) => CreateReceiptScreen(
                                        onReceiptSaved: onReceiptSaved,
                                      ),
                                    ),
                                  );
                                  if (saved == true) {
                                    onReceiptSaved?.call();
                                  }
                                },
                              ),
                            ),
                            SizedBox(width: sizes.paddingMedium),
                            Expanded(
                              child: _QuickActionButton(
                                label: AppStrings.viewPayments,
                                icon: Icons.bar_chart_rounded,
                                color: AppColors.emeraldGreen,
                                onTap: onViewAllReceipts,
                              ),
                            ),
                          ],
                        ),
                        SizedBox(height: sizes.paddingLarge),
                        Row(
                          mainAxisAlignment: MainAxisAlignment.spaceBetween,
                          children: [
                            AppText(
                              AppStrings.recentReceipts,
                              fontSize: sizes.fontMedium,
                              fontWeight: FontWeight.w700,
                              color: AppColors.darkText,
                            ),
                            GestureDetector(
                              onTap: onViewAllReceipts,
                              child: AppText(
                                AppStrings.seeAll,
                                fontSize: sizes.fontRegular,
                                fontWeight: FontWeight.w600,
                                color: AppColors.primaryBlue,
                              ),
                            ),
                          ],
                        ),
                        SizedBox(height: sizes.paddingMedium),
                        if (state.status == HomeStatus.loading &&
                            recentReceipts.isEmpty)
                          const Center(
                            child: Padding(
                              padding: EdgeInsets.all(24),
                              child: CircularProgressIndicator(),
                            ),
                          )
                        else if (recentReceipts.isEmpty)
                          Container(
                            width: double.infinity,
                            padding: EdgeInsets.all(sizes.paddingLarge),
                            decoration: BoxDecoration(
                              color: AppColors.white,
                              borderRadius: BorderRadius.circular(
                                sizes.cardBorderRadius,
                              ),
                              border: Border.all(color: AppColors.mediumGray),
                            ),
                            child: AppText(
                              AppStrings.noRecentReceipts,
                              fontSize: sizes.fontRegular,
                              color: AppColors.darkGray,
                              textAlign: TextAlign.center,
                            ),
                          )
                        else
                          Container(
                            decoration: BoxDecoration(
                              color: AppColors.white,
                              borderRadius: BorderRadius.circular(
                                sizes.cardBorderRadius,
                              ),
                              border: Border.all(color: AppColors.mediumGray),
                              boxShadow: const [
                                BoxShadow(
                                  color: AppColors.shadow,
                                  blurRadius: 8,
                                  offset: Offset(0, 2),
                                ),
                              ],
                            ),
                            clipBehavior: Clip.antiAlias,
                            child: Column(
                              children: List.generate(recentReceipts.length, (
                                index,
                              ) {
                                final receipt = recentReceipts[index];
                                return Column(
                                  children: [
                                    ReceiptTile(
                                      receipt: receipt,
                                      onTap: () async {
                                        final saved =
                                            await Navigator.of(context).push(
                                          MaterialPageRoute(
                                            builder: (_) => ReceiptPreviewScreen(
                                              receipt: receipt,
                                              onReceiptSaved: onReceiptSaved,
                                            ),
                                          ),
                                        );
                                        if (saved == true) {
                                          onReceiptSaved?.call();
                                        }
                                      },
                                    ),
                                    if (index < recentReceipts.length - 1)
                                      const Divider(
                                        height: 1,
                                        thickness: 1,
                                        color: AppColors.mediumGray,
                                        indent: 16,
                                        endIndent: 16,
                                      ),
                                  ],
                                );
                              }),
                            ),
                          ),
                      ],
                    ),
                  ),
                ],
              ),
            );
              },
            );
          },
        ),
      ),
    );
  }
}

class _HomeHeader extends StatelessWidget {
  final ResponsiveSizes sizes;
  final String userName;
  final String userInitials;
  final String receivedAmount;
  final bool isLoading;

  const _HomeHeader({
    required this.sizes,
    required this.userName,
    required this.userInitials,
    required this.receivedAmount,
    required this.isLoading,
  });

  @override
  Widget build(BuildContext context) {
    final topPadding = MediaQuery.of(context).padding.top;

    return Container(
      width: double.infinity,
      padding: EdgeInsets.fromLTRB(
        sizes.paddingMedium,
        topPadding + sizes.paddingMedium,
        sizes.paddingMedium,
        sizes.paddingXLarge + 32,
      ),
      decoration: const BoxDecoration(
        color: AppColors.primaryDarkest,
        borderRadius: BorderRadius.only(
          bottomLeft: Radius.circular(28),
          bottomRight: Radius.circular(28),
        ),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  AppText(
                    AppStrings.welcomeBackHome,
                    fontSize: sizes.fontSmall,
                    color: AppColors.white.withOpacity(0.8),
                  ),
                  AppText(
                    isLoading ? '...' : userName,
                    fontSize: sizes.fontXLarge,
                    fontWeight: FontWeight.w700,
                    color: AppColors.white,
                  ),
                ],
              ),
              Container(
                width: 48,
                height: 48,
                decoration: BoxDecoration(
                  color: AppColors.primaryDark,
                  borderRadius: BorderRadius.circular(14),
                  border: Border.all(
                    color: AppColors.white.withOpacity(0.2),
                  ),
                ),
                alignment: Alignment.center,
                child: Text(
                  userInitials,
                  style: TextStyle(
                    color: AppColors.white,
                    fontSize: sizes.fontMedium,
                    fontWeight: FontWeight.w800,
                  ),
                ),
              ),
            ],
          ),
          SizedBox(height: sizes.paddingLarge),
          AppText(
            AppStrings.paymentsReceivedMonth,
            fontSize: sizes.fontSmall,
            color: AppColors.white.withOpacity(0.75),
          ),
          SizedBox(height: sizes.paddingXSmall),
          AppText(
            isLoading ? '...' : receivedAmount,
            fontSize: sizes.fontTitleLarge,
            fontWeight: FontWeight.w800,
            color: AppColors.white,
          ),
        ],
      ),
    );
  }
}

class _SummaryCardsRow extends StatelessWidget {
  final String receivedAmount;
  final String pendingAmount;

  const _SummaryCardsRow({
    required this.receivedAmount,
    required this.pendingAmount,
  });

  @override
  Widget build(BuildContext context) {
    final sizes = ResponsiveSizes(context);

    return Row(
      children: [
        Expanded(
          child: _SummaryCard(
            dotColor: AppColors.success,
            label: AppStrings.receivedLabel,
            amount: receivedAmount,
            subtitle: AppStrings.thisMonth,
            amountColor: AppColors.success,
          ),
        ),
        SizedBox(width: sizes.paddingMedium),
        Expanded(
          child: _SummaryCard(
            dotColor: AppColors.warning,
            label: AppStrings.pendingLabel,
            amount: pendingAmount,
            subtitle: AppStrings.awaiting,
            amountColor: AppColors.warning,
          ),
        ),
      ],
    );
  }
}

class _SummaryCard extends StatelessWidget {
  final Color dotColor;
  final String label;
  final String amount;
  final String subtitle;
  final Color amountColor;

  const _SummaryCard({
    required this.dotColor,
    required this.label,
    required this.amount,
    required this.subtitle,
    required this.amountColor,
  });

  @override
  Widget build(BuildContext context) {
    final sizes = ResponsiveSizes(context);

    return Container(
      padding: EdgeInsets.all(sizes.paddingMedium),
      decoration: BoxDecoration(
        color: AppColors.white,
        borderRadius: BorderRadius.circular(sizes.cardBorderRadius),
        boxShadow: const [
          BoxShadow(
            color: AppColors.shadow,
            blurRadius: 12,
            offset: Offset(0, 4),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Container(
                width: 8,
                height: 8,
                decoration: BoxDecoration(
                  color: dotColor,
                  shape: BoxShape.circle,
                ),
              ),
              SizedBox(width: sizes.paddingXSmall),
              AppText(
                label,
                fontSize: sizes.fontSmall,
                color: AppColors.darkGray,
              ),
            ],
          ),
          SizedBox(height: sizes.paddingSmall),
          AppText(
            amount,
            fontSize: sizes.fontLarge,
            fontWeight: FontWeight.w800,
            color: amountColor,
          ),
          SizedBox(height: sizes.paddingXSmall),
          AppText(
            subtitle,
            fontSize: sizes.fontXSmall,
            color: AppColors.darkGray,
          ),
        ],
      ),
    );
  }
}

class _QuickActionButton extends StatelessWidget {
  final String label;
  final IconData icon;
  final Color color;
  final VoidCallback? onTap;

  const _QuickActionButton({
    required this.label,
    required this.icon,
    required this.color,
    this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    final sizes = ResponsiveSizes(context);

    return Material(
      color: color,
      borderRadius: BorderRadius.circular(sizes.cardBorderRadius),
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(sizes.cardBorderRadius),
        child: Container(
          padding: EdgeInsets.symmetric(vertical: sizes.paddingLarge),
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(sizes.cardBorderRadius),
            boxShadow: [
              BoxShadow(
                color: color.withOpacity(0.35),
                blurRadius: 12,
                offset: const Offset(0, 4),
              ),
            ],
          ),
          child: Column(
            children: [
              Icon(icon, color: AppColors.white, size: sizes.fontXLarge),
              SizedBox(height: sizes.paddingSmall),
              AppText(
                label,
                fontSize: sizes.fontSmall,
                fontWeight: FontWeight.w600,
                color: AppColors.white,
                textAlign: TextAlign.center,
              ),
            ],
          ),
        ),
      ),
    );
  }
}
