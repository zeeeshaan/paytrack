import 'package:cached_network_image/cached_network_image.dart';
import 'package:flutter/material.dart';
import 'package:paytrack/core/constants/app_color.dart';
import 'package:paytrack/core/constants/app_strings.dart';
import 'package:paytrack/core/constants/app_text.dart';
import 'package:paytrack/core/receipt_template/receipt_template.dart';
import 'package:paytrack/core/receipt_template/receipt_template_store.dart';
import 'package:paytrack/core/responsive/app_responsive.dart';
import 'package:paytrack/features/receipt_screen/data/models/receipt_item.dart';

class ReceiptPreviewCard extends StatelessWidget {
  final ReceiptItem receipt;
  final ReceiptTemplate? template;
  final bool showReceiptNumber;

  const ReceiptPreviewCard({
    super.key,
    required this.receipt,
    this.template,
    this.showReceiptNumber = true,
  });

  ReceiptTemplate get _t => template ?? ReceiptTemplateStore.instance.current;

  @override
  Widget build(BuildContext context) {
    return switch (_t.layout) {
      ReceiptLayoutType.classicGradient => _ClassicLayout(
        receipt: receipt,
        template: _t,
        showReceiptNumber: showReceiptNumber,
      ),
      ReceiptLayoutType.modernClean => _ModernLayout(
        receipt: receipt,
        template: _t,
        showReceiptNumber: showReceiptNumber,
      ),
      ReceiptLayoutType.boldCentered => _BoldLayout(
        receipt: receipt,
        template: _t,
        showReceiptNumber: showReceiptNumber,
      ),
      ReceiptLayoutType.splitSidebar => _SplitLayout(
        receipt: receipt,
        template: _t,
        showReceiptNumber: showReceiptNumber,
      ),
      ReceiptLayoutType.compactInvoice => _CompactLayout(
        receipt: receipt,
        template: _t,
        showReceiptNumber: showReceiptNumber,
      ),
    };
  }
}

class _CardShell extends StatelessWidget {
  final ReceiptTemplate template;
  final ReceiptItem receipt;
  final Widget child;

  const _CardShell({
    required this.template,
    required this.receipt,
    required this.child,
  });

  @override
  Widget build(BuildContext context) {
    final radius = template.cardRadius;
    final borderRadius = BorderRadius.circular(radius);

    return Container(
      width: double.infinity,
      decoration: BoxDecoration(
        color: AppColors.white,
        borderRadius: borderRadius,
        border: Border.all(color: const Color(0xFFE2E8F0)),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.14),
            blurRadius: 36,
            offset: const Offset(0, 18),
            spreadRadius: -6,
          ),
          BoxShadow(
            color: template.accentColor.withValues(alpha: 0.1),
            blurRadius: 20,
            offset: const Offset(0, 8),
          ),
        ],
      ),
      child: ClipRRect(
        borderRadius: borderRadius,
        child: Stack(
          children: [
            child,
            if (template.showPaidStamp && receipt.isFullyPaid)
              _PaidStampLayer(template: template),
          ],
        ),
      ),
    );
  }
}

class _PaidStampLayer extends StatelessWidget {
  final ReceiptTemplate template;

  const _PaidStampLayer({required this.template});

  @override
  Widget build(BuildContext context) {
    return Positioned.fill(
      child: IgnorePointer(
        child: Stack(
          children: [
            Center(
              child: Transform.rotate(
                angle: -0.42,
                child: Opacity(
                  opacity: 0.06,
                  child: Text(
                    AppStrings.paidStatus.toUpperCase(),
                    style: TextStyle(
                      fontSize: 88,
                      fontWeight: FontWeight.w900,
                      color: template.stampColor,
                      letterSpacing: 14,
                      height: 1,
                    ),
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

// ─── 1. Classic Gradient ────────────────────────────────────────────────────

class _ClassicLayout extends StatelessWidget {
  final ReceiptItem receipt;
  final ReceiptTemplate template;
  final bool showReceiptNumber;

  const _ClassicLayout({
    required this.receipt,
    required this.template,
    required this.showReceiptNumber,
  });

  @override
  Widget build(BuildContext context) {
    final sizes = ResponsiveSizes(context);

    return _CardShell(
      template: template,
      receipt: receipt,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          _gradientHeader(sizes),
          Padding(
            padding: EdgeInsets.all(sizes.paddingLarge),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                _billingRow(sizes),
                SizedBox(height: sizes.paddingLarge),
                _tableHeader(sizes),
                ...receipt.lineItems.map((i) => _tableRow(sizes, i)),
                SizedBox(height: sizes.paddingMedium),
                const Divider(color: AppColors.mediumGray, height: 1),
                SizedBox(height: sizes.paddingMedium),
                _summaryRow(sizes, AppStrings.subtotalLabel, receipt.subtotal),
                SizedBox(height: sizes.paddingMedium),
                _totalRow(sizes),
                SizedBox(height: sizes.paddingLarge),
                _footer(sizes),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _gradientHeader(ResponsiveSizes sizes) {
    final radius = template.cardRadius;
    return Container(
      width: double.infinity,
      padding: EdgeInsets.all(sizes.paddingLarge),
      decoration: BoxDecoration(
        gradient: LinearGradient(
          colors: [template.headerStart, template.headerEnd],
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
        ),
        borderRadius: BorderRadius.only(
          topLeft: Radius.circular(radius),
          topRight: Radius.circular(radius),
        ),
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Expanded(
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                _BusinessLogo(
                  logoUrl: receipt.businessLogoUrl,
                  fallbackInitials:
                      ReceiptItem.initialsFrom(receipt.businessName),
                  size: 48,
                  light: true,
                ),
                SizedBox(width: sizes.paddingMedium),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      _white(
                        receipt.businessName,
                        sizes.fontLarge,
                        FontWeight.w700,
                        sizes,
                      ),
                      SizedBox(height: sizes.paddingXSmall),
                      _whiteMuted(receipt.businessEmail, sizes),
                    ],
                  ),
                ),
              ],
            ),
          ),
          if (showReceiptNumber)
            _ReceiptNumberBadge(
              receipt: receipt,
              sizes: sizes,
              light: true,
              accent: template.accentColor,
            ),
        ],
      ),
    );
  }

  Widget _billingRow(ResponsiveSizes sizes) =>
      _BillingRow(receipt: receipt, sizes: sizes);
  Widget _tableHeader(ResponsiveSizes sizes) =>
      _TableHeader(sizes: sizes, showQty: _showQtyColumn(receipt));
  Widget _tableRow(ResponsiveSizes sizes, ReceiptLineItem item) =>
      _TableRow(sizes: sizes, item: item, showQty: _showQtyColumn(receipt));

  bool _showQtyColumn(ReceiptItem receipt) =>
      receipt.lineItems.any((item) => item.quantity > 1);
  Widget _summaryRow(ResponsiveSizes sizes, String label, String value) =>
      _SummaryRow(sizes: sizes, label: label, value: value);
  Widget _totalRow(ResponsiveSizes sizes) => _TotalRow(
    sizes: sizes,
    total: receipt.total,
    accent: template.accentColor,
  );
  Widget _footer(ResponsiveSizes sizes) =>
      _Footer(receipt: receipt, template: template, sizes: sizes);

  Widget _white(
    String text,
    double size,
    FontWeight w,
    ResponsiveSizes sizes,
  ) => AppText(text, fontSize: size, fontWeight: w, color: AppColors.white);

  Widget _whiteMuted(String text, ResponsiveSizes sizes) => AppText(
    text,
    fontSize: sizes.fontSmall,
    color: AppColors.white.withValues(alpha: 0.75),
  );
}

// ─── 2. Modern Clean ────────────────────────────────────────────────────────

class _ModernLayout extends StatelessWidget {
  final ReceiptItem receipt;
  final ReceiptTemplate template;
  final bool showReceiptNumber;

  const _ModernLayout({
    required this.receipt,
    required this.template,
    required this.showReceiptNumber,
  });

  @override
  Widget build(BuildContext context) {
    final sizes = ResponsiveSizes(context);

    return _CardShell(
      template: template,
      receipt: receipt,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Container(
            width: double.infinity,
            padding: EdgeInsets.fromLTRB(
              sizes.paddingLarge,
              sizes.paddingLarge,
              sizes.paddingLarge,
              sizes.paddingMedium,
            ),
            decoration: const BoxDecoration(color: AppColors.white),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    _BusinessLogo(
                      logoUrl: receipt.businessLogoUrl,
                      fallbackInitials:
                          ReceiptItem.initialsFrom(receipt.businessName),
                      size: 44,
                    ),
                    SizedBox(width: sizes.paddingMedium),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          AppText(
                            receipt.businessName,
                            fontSize: sizes.fontXLarge,
                            fontWeight: FontWeight.w800,
                            color: AppColors.darkText,
                          ),
                          SizedBox(height: sizes.paddingXSmall),
                          AppText(
                            receipt.businessEmail,
                            fontSize: sizes.fontSmall,
                            color: AppColors.darkGray,
                          ),
                        ],
                      ),
                    ),
                    if (showReceiptNumber)
                      Container(
                        padding: EdgeInsets.symmetric(
                          horizontal: sizes.paddingSmall,
                          vertical: sizes.paddingXSmall,
                        ),
                        decoration: BoxDecoration(
                          color: template.accentColor.withOpacity(0.12),
                          borderRadius: BorderRadius.circular(8),
                        ),
                        child: AppText(
                          receipt.isDraft
                              ? 'DRAFT'
                              : receipt.formattedReceiptNumber,
                          fontSize: sizes.fontSmall,
                          fontWeight: FontWeight.w700,
                          color: template.accentColor,
                        ),
                      ),
                  ],
                ),
                SizedBox(height: sizes.paddingMedium),
                Container(
                  height: 4,
                  decoration: BoxDecoration(
                    color: template.accentColor,
                    borderRadius: BorderRadius.circular(2),
                  ),
                ),
              ],
            ),
          ),
          Padding(
            padding: EdgeInsets.fromLTRB(
              sizes.paddingLarge,
              sizes.paddingSmall,
              sizes.paddingLarge,
              sizes.paddingLarge,
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    Expanded(
                      child: _infoBox(
                        sizes,
                        AppStrings.billedTo,
                        receipt.clientName,
                        null,
                      ),
                    ),
                    SizedBox(width: sizes.paddingSmall),
                    Expanded(
                      child: _infoBox(
                        sizes,
                        AppStrings.dateLabel,
                        receipt.previewDate,
                        null,
                      ),
                    ),
                  ],
                ),
                SizedBox(height: sizes.paddingMedium),
                ...receipt.lineItems.map(
                  (item) => Padding(
                    padding: EdgeInsets.only(bottom: sizes.paddingSmall),
                    child: Container(
                      padding: EdgeInsets.all(sizes.paddingMedium),
                      decoration: BoxDecoration(
                        color: AppColors.lightGray,
                        borderRadius: BorderRadius.circular(12),
                        border: Border.all(color: AppColors.mediumGray),
                      ),
                      child: Row(
                        children: [
                          Expanded(
                            child: AppText(
                              item.name,
                              fontSize: sizes.fontRegular,
                              fontWeight: FontWeight.w600,
                              color: AppColors.darkText,
                            ),
                          ),
                          AppText(
                            item.amount,
                            fontSize: sizes.fontRegular,
                            fontWeight: FontWeight.w700,
                            color: template.accentColor,
                          ),
                        ],
                      ),
                    ),
                  ),
                ),
                SizedBox(height: sizes.paddingSmall),
                _summaryRow(sizes, AppStrings.subtotalLabel, receipt.subtotal),
                SizedBox(height: sizes.paddingMedium),
                Container(
                  width: double.infinity,
                  padding: EdgeInsets.all(sizes.paddingMedium),
                  decoration: BoxDecoration(
                    color: template.accentColor,
                    borderRadius: BorderRadius.circular(12),
                  ),
                  child: Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      AppText(
                        AppStrings.totalLabel,
                        fontSize: sizes.fontMedium,
                        fontWeight: FontWeight.w700,
                        color: AppColors.white,
                      ),
                      AppText(
                        receipt.total,
                        fontSize: sizes.fontXLarge,
                        fontWeight: FontWeight.w800,
                        color: AppColors.white,
                      ),
                    ],
                  ),
                ),
                SizedBox(height: sizes.paddingMedium),
                _Footer(receipt: receipt, template: template, sizes: sizes),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _infoBox(
    ResponsiveSizes sizes,
    String label,
    String value,
    String? sub,
  ) {
    return Container(
      padding: EdgeInsets.all(sizes.paddingMedium),
      decoration: BoxDecoration(
        color: AppColors.lightGray,
        borderRadius: BorderRadius.circular(10),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          AppText(
            label,
            fontSize: sizes.fontXSmall,
            fontWeight: FontWeight.w600,
            color: AppColors.darkGray,
          ),
          SizedBox(height: sizes.paddingXSmall),
          AppText(
            value,
            fontSize: sizes.fontSmall,
            fontWeight: FontWeight.w600,
            color: AppColors.darkText,
          ),
          if (sub != null) ...[
            SizedBox(height: 2),
            AppText(sub, fontSize: sizes.fontXSmall, color: AppColors.darkGray),
          ],
        ],
      ),
    );
  }

  Widget _summaryRow(ResponsiveSizes sizes, String label, String value) =>
      _SummaryRow(sizes: sizes, label: label, value: value);
}

// ─── 3. Bold Centered ─────────────────────────────────────────────────────

class _BoldLayout extends StatelessWidget {
  final ReceiptItem receipt;
  final ReceiptTemplate template;
  final bool showReceiptNumber;

  const _BoldLayout({
    required this.receipt,
    required this.template,
    required this.showReceiptNumber,
  });

  @override
  Widget build(BuildContext context) {
    final sizes = ResponsiveSizes(context);
    final initials = receipt.businessName
        .split(' ')
        .map((w) => w.isNotEmpty ? w[0] : '')
        .take(2)
        .join()
        .toUpperCase();

    return _CardShell(
      template: template,
      receipt: receipt,
      child: Column(
        children: [
          Container(
            width: double.infinity,
            padding: EdgeInsets.all(sizes.paddingXLarge),
            decoration: BoxDecoration(
              gradient: LinearGradient(
                colors: [
                  template.headerStart.withValues(alpha: 0.12),
                  template.headerEnd.withValues(alpha: 0.06),
                ],
                begin: Alignment.topCenter,
                end: Alignment.bottomCenter,
              ),
            ),
            child: Column(
              children: [
                _BusinessLogo(
                  logoUrl: receipt.businessLogoUrl,
                  fallbackInitials: initials,
                  size: 64,
                  accentGradient: LinearGradient(
                    colors: [template.headerStart, template.headerEnd],
                  ),
                ),
                SizedBox(height: sizes.paddingMedium),
                AppText(
                  receipt.businessName,
                  fontSize: sizes.fontXLarge,
                  fontWeight: FontWeight.w800,
                  color: AppColors.darkText,
                  textAlign: TextAlign.center,
                ),
                SizedBox(height: sizes.paddingXSmall),
                AppText(
                  receipt.businessEmail,
                  fontSize: sizes.fontSmall,
                  color: AppColors.darkGray,
                  textAlign: TextAlign.center,
                ),
                SizedBox(height: sizes.paddingMedium),
                if (showReceiptNumber)
                  Container(
                    padding: EdgeInsets.symmetric(
                      horizontal: sizes.paddingMedium,
                      vertical: sizes.paddingSmall,
                    ),
                    decoration: BoxDecoration(
                      color: template.accentColor,
                      borderRadius: BorderRadius.circular(999),
                    ),
                    child: AppText(
                      receipt.isDraft
                          ? 'DRAFT'
                          : '${AppStrings.receiptLabel} · ${receipt.formattedReceiptNumber}',
                      fontSize: sizes.fontSmall,
                      fontWeight: FontWeight.w700,
                      color: AppColors.white,
                    ),
                  ),
              ],
            ),
          ),
          Padding(
            padding: EdgeInsets.all(sizes.paddingLarge),
            child: Column(
              children: [
                AppText(
                  AppStrings.billedTo,
                  fontSize: sizes.fontXSmall,
                  fontWeight: FontWeight.w600,
                  color: AppColors.darkGray,
                ),
                SizedBox(height: sizes.paddingXSmall),
                AppText(
                  receipt.clientName,
                  fontSize: sizes.fontMedium,
                  fontWeight: FontWeight.w700,
                  color: AppColors.darkText,
                  textAlign: TextAlign.center,
                ),
                AppText(
                  receipt.previewDate,
                  fontSize: sizes.fontSmall,
                  color: AppColors.darkGray,
                  textAlign: TextAlign.center,
                ),
                SizedBox(height: sizes.paddingLarge),
                ...receipt.lineItems.map(
                  (item) => Padding(
                    padding: EdgeInsets.only(bottom: sizes.paddingMedium),
                    child: Row(
                      children: [
                        Container(
                          width: 6,
                          height: 40,
                          decoration: BoxDecoration(
                            color: template.accentColor,
                            borderRadius: BorderRadius.circular(3),
                          ),
                        ),
                        SizedBox(width: sizes.paddingMedium),
                        Expanded(
                          child: AppText(
                            item.name,
                            fontSize: sizes.fontRegular,
                            fontWeight: FontWeight.w600,
                            color: AppColors.darkText,
                          ),
                        ),
                        AppText(
                          item.amount,
                          fontSize: sizes.fontRegular,
                          fontWeight: FontWeight.w700,
                          color: AppColors.darkText,
                        ),
                      ],
                    ),
                  ),
                ),
                const Divider(color: AppColors.mediumGray),
                SizedBox(height: sizes.paddingMedium),
                AppText(
                  receipt.total,
                  fontSize: sizes.fontTitleLarge,
                  fontWeight: FontWeight.w800,
                  color: template.accentColor,
                  textAlign: TextAlign.center,
                ),
                AppText(
                  AppStrings.totalLabel,
                  fontSize: sizes.fontSmall,
                  color: AppColors.darkGray,
                  textAlign: TextAlign.center,
                ),
                SizedBox(height: sizes.paddingLarge),
                _Footer(receipt: receipt, template: template, sizes: sizes),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

// ─── 4. Split Sidebar ───────────────────────────────────────────────────────

class _SplitLayout extends StatelessWidget {
  final ReceiptItem receipt;
  final ReceiptTemplate template;
  final bool showReceiptNumber;

  const _SplitLayout({
    required this.receipt,
    required this.template,
    required this.showReceiptNumber,
  });

  @override
  Widget build(BuildContext context) {
    final sizes = ResponsiveSizes(context);

    return _CardShell(
      template: template,
      receipt: receipt,
      child: IntrinsicHeight(
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Container(
              width: sizes.isPhone ? 110 : 140,
              padding: EdgeInsets.all(sizes.paddingMedium),
              decoration: BoxDecoration(
                gradient: LinearGradient(
                  colors: [template.headerStart, template.headerEnd],
                  begin: Alignment.topCenter,
                  end: Alignment.bottomCenter,
                ),
                borderRadius: BorderRadius.only(
                  topLeft: Radius.circular(template.cardRadius),
                  bottomLeft: Radius.circular(template.cardRadius),
                ),
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  _BusinessLogo(
                    logoUrl: receipt.businessLogoUrl,
                    fallbackInitials:
                        ReceiptItem.initialsFrom(receipt.businessName),
                    size: 40,
                    light: true,
                  ),
                  SizedBox(height: sizes.paddingSmall),
                  AppText(
                    receipt.businessName,
                    fontSize: sizes.fontSmall,
                    fontWeight: FontWeight.w700,
                    color: AppColors.white,
                    maxLines: 3,
                  ),
                  SizedBox(height: sizes.paddingSmall),
                  AppText(
                    receipt.businessEmail,
                    fontSize: sizes.fontXSmall,
                    color: AppColors.white.withOpacity(0.75),
                    maxLines: 3,
                  ),
                  const Spacer(),
                  if (showReceiptNumber) ...[
                    AppText(
                      AppStrings.receiptLabel,
                      fontSize: sizes.fontXSmall,
                      fontWeight: FontWeight.w600,
                      color: AppColors.white.withOpacity(0.7),
                    ),
                    AppText(
                      receipt.isDraft ? 'DRAFT' : receipt.formattedReceiptNumber,
                      fontSize: sizes.fontSmall,
                      fontWeight: FontWeight.w700,
                      color: AppColors.white,
                    ),
                  ],
                ],
              ),
            ),
            Expanded(
              child: Padding(
                padding: EdgeInsets.all(sizes.paddingMedium),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    _BillingRow(receipt: receipt, sizes: sizes),
                    SizedBox(height: sizes.paddingMedium),
                    _TableHeader(
                      sizes: sizes,
                      showQty: receipt.lineItems.any((i) => i.quantity > 1),
                    ),
                    ...receipt.lineItems.map(
                      (i) => _TableRow(
                        sizes: sizes,
                        item: i,
                        showQty: receipt.lineItems.any((x) => x.quantity > 1),
                      ),
                    ),
                    SizedBox(height: sizes.paddingSmall),
                    const Divider(color: AppColors.mediumGray, height: 1),
                    SizedBox(height: sizes.paddingSmall),
                    _SummaryRow(
                      sizes: sizes,
                      label: AppStrings.subtotalLabel,
                      value: receipt.subtotal,
                    ),
                    SizedBox(height: sizes.paddingSmall),
                    _TotalRow(
                      sizes: sizes,
                      total: receipt.total,
                      accent: template.accentColor,
                    ),
                    SizedBox(height: sizes.paddingMedium),
                    _Footer(receipt: receipt, template: template, sizes: sizes),
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

// ─── 5. Compact Invoice ─────────────────────────────────────────────────────

class _CompactLayout extends StatelessWidget {
  final ReceiptItem receipt;
  final ReceiptTemplate template;
  final bool showReceiptNumber;

  const _CompactLayout({
    required this.receipt,
    required this.template,
    required this.showReceiptNumber,
  });

  @override
  Widget build(BuildContext context) {
    final sizes = ResponsiveSizes(context);

    return _CardShell(
      template: template,
      receipt: receipt,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Container(
            width: double.infinity,
            padding: EdgeInsets.symmetric(
              horizontal: sizes.paddingLarge,
              vertical: sizes.paddingMedium,
            ),
            decoration: BoxDecoration(
              color: template.headerStart,
              borderRadius: BorderRadius.only(
                topLeft: Radius.circular(template.cardRadius),
                topRight: Radius.circular(template.cardRadius),
              ),
            ),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Row(
                  children: [
                    _BusinessLogo(
                      logoUrl: receipt.businessLogoUrl,
                      fallbackInitials:
                          ReceiptItem.initialsFrom(receipt.businessName),
                      size: 36,
                      light: true,
                    ),
                    SizedBox(width: sizes.paddingSmall),
                    Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        AppText(
                          receipt.businessName,
                          fontSize: sizes.fontMedium,
                          fontWeight: FontWeight.w700,
                          color: AppColors.white,
                        ),
                        AppText(
                          receipt.businessEmail,
                          fontSize: sizes.fontXSmall,
                          color: AppColors.white.withOpacity(0.75),
                        ),
                      ],
                    ),
                  ],
                ),
                if (showReceiptNumber)
                  AppText(
                    receipt.isDraft ? 'DRAFT' : receipt.formattedReceiptNumber,
                    fontSize: sizes.fontSmall,
                    fontWeight: FontWeight.w700,
                    color: template.accentColor,
                  ),
              ],
            ),
          ),
          Padding(
            padding: EdgeInsets.all(sizes.paddingMedium),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                _BillingRow(receipt: receipt, sizes: sizes),
                SizedBox(height: sizes.paddingMedium),
                Container(
                  decoration: BoxDecoration(
                    border: Border.all(color: AppColors.mediumGray),
                    borderRadius: BorderRadius.circular(8),
                  ),
                  clipBehavior: Clip.antiAlias,
                  child: Column(
                    children: [
                      Container(
                        padding: EdgeInsets.symmetric(
                          horizontal: sizes.paddingSmall,
                          vertical: sizes.paddingSmall,
                        ),
                        color: template.accentColor.withOpacity(0.15),
                        child: Row(
                          children: [
                            Expanded(
                              child: _label(AppStrings.itemLabel, sizes),
                            ),
                            Expanded(
                              child: Align(
                                alignment: Alignment.centerRight,
                                child: _label(AppStrings.amountLabel, sizes),
                              ),
                            ),
                          ],
                        ),
                      ),
                      ...receipt.lineItems.asMap().entries.map((entry) {
                        final index = entry.key;
                        final item = entry.value;
                        return Container(
                          color: index.isOdd
                              ? AppColors.lightGray
                              : AppColors.white,
                          padding: EdgeInsets.symmetric(
                            horizontal: sizes.paddingSmall,
                            vertical: sizes.paddingSmall,
                          ),
                          child: Row(
                            children: [
                              Expanded(
                                child: AppText(
                                  item.name,
                                  fontSize: sizes.fontSmall,
                                  color: AppColors.darkText,
                                ),
                              ),
                              Expanded(
                                child: Align(
                                  alignment: Alignment.centerRight,
                                  child: AppText(
                                    item.amount,
                                    fontSize: sizes.fontSmall,
                                    fontWeight: FontWeight.w600,
                                    color: AppColors.darkText,
                                  ),
                                ),
                              ),
                            ],
                          ),
                        );
                      }),
                    ],
                  ),
                ),
                SizedBox(height: sizes.paddingMedium),
                Align(
                  alignment: Alignment.centerRight,
                  child: Container(
                    width: sizes.isPhone ? double.infinity : 220,
                    padding: EdgeInsets.all(sizes.paddingMedium),
                    decoration: BoxDecoration(
                      border: Border.all(color: AppColors.mediumGray),
                      borderRadius: BorderRadius.circular(8),
                      color: AppColors.lightGray,
                    ),
                    child: Column(
                      children: [
                        _SummaryRow(
                          sizes: sizes,
                          label: AppStrings.subtotalLabel,
                          value: receipt.subtotal,
                        ),
                        SizedBox(height: sizes.paddingSmall),
                        const Divider(color: AppColors.mediumGray, height: 1),
                        SizedBox(height: sizes.paddingSmall),
                        _TotalRow(
                          sizes: sizes,
                          total: receipt.total,
                          accent: template.accentColor,
                        ),
                      ],
                    ),
                  ),
                ),
                SizedBox(height: sizes.paddingMedium),
                _Footer(receipt: receipt, template: template, sizes: sizes),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _label(String text, ResponsiveSizes sizes) => AppText(
    text,
    fontSize: sizes.fontXSmall,
    fontWeight: FontWeight.w700,
    color: AppColors.darkGray,
  );
}

// ─── Shared helpers ─────────────────────────────────────────────────────────

class _ReceiptNumberBadge extends StatelessWidget {
  final ReceiptItem receipt;
  final ResponsiveSizes sizes;
  final bool light;
  final Color? accent;

  const _ReceiptNumberBadge({
    required this.receipt,
    required this.sizes,
    this.light = false,
    this.accent,
  });

  @override
  Widget build(BuildContext context) {
    if (receipt.isDraft) {
      return Container(
        padding: EdgeInsets.symmetric(
          horizontal: sizes.paddingSmall,
          vertical: sizes.paddingXSmall,
        ),
        decoration: BoxDecoration(
          color: light
              ? AppColors.white.withValues(alpha: 0.14)
              : AppColors.lightGray,
          borderRadius: BorderRadius.circular(8),
          border: Border.all(
            color: light
                ? AppColors.white.withValues(alpha: 0.35)
                : AppColors.mediumGray,
          ),
        ),
        child: AppText(
          'DRAFT',
          fontSize: sizes.fontSmall,
          fontWeight: FontWeight.w800,
          color: light ? AppColors.white : AppColors.darkGray,
        ),
      );
    }

    final labelColor =
        light ? AppColors.white.withValues(alpha: 0.7) : AppColors.darkGray;
    final valueColor = light ? AppColors.white : AppColors.darkText;
    final chipColor = light
        ? AppColors.white.withValues(alpha: 0.12)
        : (accent ?? AppColors.primaryBlue).withValues(alpha: 0.1);

    return Column(
      crossAxisAlignment: CrossAxisAlignment.end,
      children: [
        AppText(
          AppStrings.receiptLabel,
          fontSize: sizes.fontXSmall,
          fontWeight: FontWeight.w600,
          color: labelColor,
        ),
        SizedBox(height: sizes.paddingXSmall),
        Container(
          padding: EdgeInsets.symmetric(
            horizontal: sizes.paddingSmall,
            vertical: 4,
          ),
          decoration: BoxDecoration(
            color: chipColor,
            borderRadius: BorderRadius.circular(8),
          ),
          child: AppText(
            receipt.formattedReceiptNumber,
            fontSize: sizes.fontSmall,
            fontWeight: FontWeight.w800,
            color: valueColor,
          ),
        ),
      ],
    );
  }
}

class _BillingRow extends StatelessWidget {
  final ReceiptItem receipt;
  final ResponsiveSizes sizes;

  const _BillingRow({required this.receipt, required this.sizes});

  @override
  Widget build(BuildContext context) {
    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              _sectionLabel(sizes, AppStrings.billedTo),
              SizedBox(height: sizes.paddingXSmall),
              AppText(
                receipt.clientName,
                fontSize: sizes.fontRegular,
                fontWeight: FontWeight.w700,
                color: AppColors.darkText,
              ),
              if (receipt.projectName != null &&
                  receipt.projectName!.trim().isNotEmpty) ...[
                SizedBox(height: sizes.paddingSmall),
                _sectionLabel(sizes, AppStrings.projectNameLabel.toUpperCase()),
                SizedBox(height: sizes.paddingXSmall),
                AppText(
                  receipt.projectName!,
                  fontSize: sizes.fontSmall,
                  fontWeight: FontWeight.w600,
                  color: AppColors.darkText,
                ),
              ],
              if (receipt.notes != null && receipt.notes!.trim().isNotEmpty) ...[
                SizedBox(height: sizes.paddingSmall),
                AppText(
                  receipt.notes!,
                  fontSize: sizes.fontSmall,
                  color: AppColors.darkGray,
                ),
              ],
            ],
          ),
        ),
        Column(
          crossAxisAlignment: CrossAxisAlignment.end,
          children: [
            _sectionLabel(sizes, AppStrings.dateLabel),
            SizedBox(height: sizes.paddingXSmall),
            AppText(
              receipt.previewDate,
              fontSize: sizes.fontSmall,
              fontWeight: FontWeight.w600,
              color: AppColors.darkText,
            ),
          ],
        ),
      ],
    );
  }
}

class _TableHeader extends StatelessWidget {
  final ResponsiveSizes sizes;
  final bool showQty;

  const _TableHeader({required this.sizes, this.showQty = false});

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: EdgeInsets.only(bottom: sizes.paddingSmall),
      child: Container(
        padding: EdgeInsets.symmetric(
          horizontal: sizes.paddingSmall,
          vertical: sizes.paddingSmall,
        ),
        decoration: BoxDecoration(
          color: AppColors.lightGray,
          borderRadius: BorderRadius.circular(8),
        ),
        child: Row(
          children: [
            Expanded(
              flex: showQty ? 5 : 1,
              child: _sectionLabel(sizes, AppStrings.itemLabel),
            ),
            if (showQty)
              Expanded(child: _sectionLabel(sizes, AppStrings.qtyLabel)),
            Expanded(
              flex: showQty ? 3 : 1,
              child: Align(
                alignment: Alignment.centerRight,
                child: _sectionLabel(sizes, AppStrings.amountLabel),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _TableRow extends StatelessWidget {
  final ResponsiveSizes sizes;
  final ReceiptLineItem item;
  final bool showQty;

  const _TableRow({
    required this.sizes,
    required this.item,
    this.showQty = false,
  });

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: EdgeInsets.symmetric(vertical: sizes.paddingSmall),
      child: Row(
        children: [
          Expanded(
            flex: showQty ? 5 : 1,
            child: AppText(
              item.name,
              fontSize: sizes.fontRegular,
              fontWeight: FontWeight.w500,
              color: AppColors.darkText,
            ),
          ),
          if (showQty)
            Expanded(
              child: AppText(
                '${item.quantity}',
                fontSize: sizes.fontRegular,
                color: AppColors.darkGray,
              ),
            ),
          Expanded(
            flex: showQty ? 3 : 1,
            child: Align(
              alignment: Alignment.centerRight,
              child: AppText(
                item.amount,
                fontSize: sizes.fontRegular,
                fontWeight: FontWeight.w600,
                color: AppColors.darkText,
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _SummaryRow extends StatelessWidget {
  final ResponsiveSizes sizes;
  final String label;
  final String value;
  final bool highlight;

  const _SummaryRow({
    required this.sizes,
    required this.label,
    required this.value,
    this.highlight = false,
  });

  @override
  Widget build(BuildContext context) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        AppText(label, fontSize: sizes.fontRegular, color: AppColors.darkGray),
        AppText(
          value,
          fontSize: sizes.fontRegular,
          fontWeight: FontWeight.w600,
          color: highlight ? AppColors.warning : AppColors.darkText,
        ),
      ],
    );
  }
}

class _TotalRow extends StatelessWidget {
  final ResponsiveSizes sizes;
  final String total;
  final Color accent;

  const _TotalRow({
    required this.sizes,
    required this.total,
    required this.accent,
  });

  @override
  Widget build(BuildContext context) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        AppText(
          AppStrings.totalLabel,
          fontSize: sizes.fontLarge,
          fontWeight: FontWeight.w700,
          color: AppColors.darkText,
        ),
        Container(
          padding: EdgeInsets.symmetric(
            horizontal: sizes.paddingMedium,
            vertical: sizes.paddingXSmall,
          ),
          decoration: BoxDecoration(
            color: accent.withValues(alpha: 0.1),
            borderRadius: BorderRadius.circular(10),
          ),
          child: AppText(
            total,
            fontSize: sizes.fontXLarge,
            fontWeight: FontWeight.w800,
            color: accent,
          ),
        ),
      ],
    );
  }
}

class _Footer extends StatelessWidget {
  final ReceiptItem receipt;
  final ReceiptTemplate template;
  final ResponsiveSizes sizes;

  const _Footer({
    required this.receipt,
    required this.template,
    required this.sizes,
  });

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        _PaymentSummary(
          receipt: receipt,
          template: template,
          sizes: sizes,
        ),
        Padding(
          padding: EdgeInsets.only(top: sizes.paddingSmall),
          child: Container(
            width: double.infinity,
            padding: EdgeInsets.only(top: sizes.paddingMedium),
            decoration: const BoxDecoration(
              border: Border(
                top: BorderSide(color: AppColors.mediumGray, width: 1),
              ),
            ),
            child: AppText(
              AppStrings.thankYouMessage,
              fontSize: sizes.fontSmall,
              color: AppColors.darkGray,
              textAlign: TextAlign.center,
            ),
          ),
        ),
      ],
    );
  }
}

class _PaymentSummary extends StatelessWidget {
  final ReceiptItem receipt;
  final ReceiptTemplate template;
  final ResponsiveSizes sizes;

  const _PaymentSummary({
    required this.receipt,
    required this.template,
    required this.sizes,
  });

  @override
  Widget build(BuildContext context) {
    if (receipt.amountPaid <= 0 && receipt.isFullyPaid) {
      return const SizedBox.shrink();
    }

    final isFullyPaid = receipt.isFullyPaid;

    if (isFullyPaid) {
      return Container(
        width: double.infinity,
        margin: EdgeInsets.only(
          top: sizes.paddingSmall,
          bottom: sizes.paddingMedium,
        ),
        padding: EdgeInsets.symmetric(
          horizontal: sizes.paddingMedium,
          vertical: sizes.paddingMedium,
        ),
        decoration: BoxDecoration(
          gradient: LinearGradient(
            colors: [
              _darken(template.stampColor, 0.35),
              template.stampColor,
            ],
            begin: Alignment.centerLeft,
            end: Alignment.centerRight,
          ),
          borderRadius: BorderRadius.circular(12),
          boxShadow: [
            BoxShadow(
              color: template.stampColor.withValues(alpha: 0.35),
              blurRadius: 12,
              offset: const Offset(0, 5),
            ),
          ],
        ),
        child: Row(
          children: [
            Container(
              width: 40,
              height: 40,
              decoration: BoxDecoration(
                color: AppColors.white.withValues(alpha: 0.18),
                shape: BoxShape.circle,
              ),
              alignment: Alignment.center,
              child: const Icon(
                Icons.check_rounded,
                color: AppColors.white,
                size: 22,
              ),
            ),
            SizedBox(width: sizes.paddingMedium),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  AppText(
                    AppStrings.amountPaidLabel,
                    fontSize: sizes.fontXSmall,
                    fontWeight: FontWeight.w600,
                    color: AppColors.white.withValues(alpha: 0.8),
                  ),
                  SizedBox(height: 2),
                  AppText(
                    receipt.formattedAmountPaid,
                    fontSize: sizes.fontLarge,
                    fontWeight: FontWeight.w800,
                    color: AppColors.white,
                  ),
                ],
              ),
            ),
            Container(
              padding: EdgeInsets.symmetric(
                horizontal: sizes.paddingMedium,
                vertical: sizes.paddingSmall,
              ),
              decoration: BoxDecoration(
                border: Border.all(
                  color: AppColors.white.withValues(alpha: 0.9),
                  width: 2,
                ),
                borderRadius: BorderRadius.circular(8),
              ),
              child: Text(
                AppStrings.paidStatus.toUpperCase(),
                style: TextStyle(
                  fontSize: sizes.fontSmall,
                  fontWeight: FontWeight.w900,
                  color: AppColors.white,
                  letterSpacing: 2.5,
                ),
              ),
            ),
          ],
        ),
      );
    }

    return Container(
      width: double.infinity,
      margin: EdgeInsets.only(
        top: sizes.paddingSmall,
        bottom: sizes.paddingMedium,
      ),
      padding: EdgeInsets.all(sizes.paddingMedium),
      decoration: BoxDecoration(
        color: AppColors.primaryDark.withValues(alpha: 0.04),
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: AppColors.mediumGray),
      ),
      child: Column(
        children: [
          if (receipt.amountPaid > 0) ...[
            _SummaryRow(
              sizes: sizes,
              label: AppStrings.amountPaidLabel,
              value: receipt.formattedAmountPaid,
            ),
            if (receipt.amountPending > 0) ...[
              SizedBox(height: sizes.paddingSmall),
              const Divider(color: AppColors.mediumGray, height: 1),
              SizedBox(height: sizes.paddingSmall),
            ],
          ],
          if (receipt.amountPending > 0)
            Container(
              width: double.infinity,
              padding: EdgeInsets.symmetric(
                horizontal: sizes.paddingSmall,
                vertical: sizes.paddingSmall,
              ),
              decoration: BoxDecoration(
                color: AppColors.warning.withValues(alpha: 0.12),
                borderRadius: BorderRadius.circular(8),
                border: Border.all(
                  color: AppColors.warning.withValues(alpha: 0.35),
                ),
              ),
              child: _SummaryRow(
                sizes: sizes,
                label: AppStrings.paymentLeftLabel,
                value: receipt.formattedAmountPending,
                highlight: true,
              ),
            ),
        ],
      ),
    );
  }

  static Color _darken(Color color, double amount) {
    final hsl = HSLColor.fromColor(color);
    return hsl
        .withLightness((hsl.lightness - amount).clamp(0.0, 1.0))
        .toColor();
  }
}

class _BusinessLogo extends StatelessWidget {
  final String? logoUrl;
  final String fallbackInitials;
  final double size;
  final bool light;
  final Gradient? accentGradient;

  const _BusinessLogo({
    required this.logoUrl,
    required this.fallbackInitials,
    required this.size,
    this.light = false,
    this.accentGradient,
  });

  @override
  Widget build(BuildContext context) {
    if (logoUrl != null && logoUrl!.isNotEmpty) {
      return ClipRRect(
        borderRadius: BorderRadius.circular(size * 0.2),
        child: CachedNetworkImage(
          imageUrl: logoUrl!,
          width: size,
          height: size,
          fit: BoxFit.cover,
          placeholder: (_, __) => _fallback(),
          errorWidget: (_, __, ___) => _fallback(),
        ),
      );
    }

    return _fallback();
  }

  Widget _fallback() {
    return Container(
      width: size,
      height: size,
      decoration: BoxDecoration(
        gradient: accentGradient ??
            LinearGradient(
              colors: light
                  ? [
                      AppColors.white.withOpacity(0.25),
                      AppColors.white.withOpacity(0.12),
                    ]
                  : [
                      AppColors.primaryBlue.withOpacity(0.15),
                      AppColors.primaryBlue.withOpacity(0.08),
                    ],
            ),
        borderRadius: BorderRadius.circular(size * 0.2),
        border: light
            ? Border.all(color: AppColors.white.withOpacity(0.3))
            : null,
      ),
      alignment: Alignment.center,
      child: Text(
        fallbackInitials,
        style: TextStyle(
          color: light ? AppColors.white : AppColors.primaryBlue,
          fontSize: size * 0.32,
          fontWeight: FontWeight.w800,
        ),
      ),
    );
  }
}

Widget _sectionLabel(ResponsiveSizes sizes, String text) {
  return AppText(
    text,
    fontSize: sizes.fontXSmall,
    fontWeight: FontWeight.w600,
    color: AppColors.darkGray,
  );
}
