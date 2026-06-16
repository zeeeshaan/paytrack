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

  const ReceiptPreviewCard({super.key, required this.receipt, this.template});

  ReceiptTemplate get _t => template ?? ReceiptTemplateStore.instance.current;

  @override
  Widget build(BuildContext context) {
    return switch (_t.layout) {
      ReceiptLayoutType.classicGradient => _ClassicLayout(
        receipt: receipt,
        template: _t,
      ),
      ReceiptLayoutType.modernClean => _ModernLayout(
        receipt: receipt,
        template: _t,
      ),
      ReceiptLayoutType.boldCentered => _BoldLayout(
        receipt: receipt,
        template: _t,
      ),
      ReceiptLayoutType.splitSidebar => _SplitLayout(
        receipt: receipt,
        template: _t,
      ),
      ReceiptLayoutType.compactInvoice => _CompactLayout(
        receipt: receipt,
        template: _t,
      ),
    };
  }
}

class _CardShell extends StatelessWidget {
  final ReceiptTemplate template;
  final Widget child;

  const _CardShell({required this.template, required this.child});

  @override
  Widget build(BuildContext context) {
    return Container(
      width: double.infinity,
      decoration: BoxDecoration(
        color: AppColors.white,
        borderRadius: BorderRadius.circular(template.cardRadius + 4),
        border: Border.all(color: AppColors.white.withOpacity(0.08)),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.35),
            blurRadius: 24,
            offset: const Offset(0, 10),
          ),
        ],
      ),
      clipBehavior: Clip.antiAlias,
      child: child,
    );
  }
}

// ─── 1. Classic Gradient ────────────────────────────────────────────────────

class _ClassicLayout extends StatelessWidget {
  final ReceiptItem receipt;
  final ReceiptTemplate template;

  const _ClassicLayout({required this.receipt, required this.template});

  @override
  Widget build(BuildContext context) {
    final sizes = ResponsiveSizes(context);

    return _CardShell(
      template: template,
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
                SizedBox(height: sizes.paddingSmall),
                _summaryRow(sizes, AppStrings.taxLabel, receipt.tax),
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
    return Container(
      width: double.infinity,
      padding: EdgeInsets.all(sizes.paddingLarge),
      decoration: BoxDecoration(
        gradient: LinearGradient(
          colors: [template.headerStart, template.headerEnd],
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
        ),
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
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
          _receiptIdBlock(sizes, light: true),
        ],
      ),
    );
  }

  Widget _billingRow(ResponsiveSizes sizes) =>
      _BillingRow(receipt: receipt, sizes: sizes);
  Widget _tableHeader(ResponsiveSizes sizes) => _TableHeader(sizes: sizes);
  Widget _tableRow(ResponsiveSizes sizes, ReceiptLineItem item) =>
      _TableRow(sizes: sizes, item: item);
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
    color: AppColors.white.withOpacity(0.75),
  );

  Widget _receiptIdBlock(ResponsiveSizes sizes, {required bool light}) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.end,
      children: [
        AppText(
          AppStrings.receiptLabel,
          fontSize: sizes.fontXSmall,
          fontWeight: FontWeight.w600,
          color: light ? AppColors.white.withOpacity(0.7) : AppColors.darkGray,
        ),
        SizedBox(height: sizes.paddingXSmall),
        AppText(
          receipt.id,
          fontSize: sizes.fontMedium,
          fontWeight: FontWeight.w700,
          color: light ? AppColors.white : AppColors.darkText,
        ),
      ],
    );
  }
}

// ─── 2. Modern Clean ────────────────────────────────────────────────────────

class _ModernLayout extends StatelessWidget {
  final ReceiptItem receipt;
  final ReceiptTemplate template;

  const _ModernLayout({required this.receipt, required this.template});

  @override
  Widget build(BuildContext context) {
    final sizes = ResponsiveSizes(context);

    return _CardShell(
      template: template,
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
                        receipt.id,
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
                        receipt.clientEmail,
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
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                AppText(
                                  item.name,
                                  fontSize: sizes.fontRegular,
                                  fontWeight: FontWeight.w600,
                                  color: AppColors.darkText,
                                ),
                                AppText(
                                  'Qty: ${item.quantity}',
                                  fontSize: sizes.fontSmall,
                                  color: AppColors.darkGray,
                                ),
                              ],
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
                SizedBox(height: sizes.paddingXSmall),
                _summaryRow(sizes, AppStrings.taxLabel, receipt.tax),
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

  const _BoldLayout({required this.receipt, required this.template});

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
      child: Column(
        children: [
          Container(
            width: double.infinity,
            padding: EdgeInsets.all(sizes.paddingXLarge),
            decoration: BoxDecoration(
              gradient: LinearGradient(
                colors: [
                  template.headerStart.withOpacity(0.12),
                  template.headerEnd.withOpacity(0.06),
                ],
                begin: Alignment.topCenter,
                end: Alignment.bottomCenter,
              ),
            ),
            child: Column(
              children: [
                Container(
                  width: 64,
                  height: 64,
                  decoration: BoxDecoration(
                    gradient: LinearGradient(
                      colors: [template.headerStart, template.headerEnd],
                    ),
                    shape: BoxShape.circle,
                  ),
                  alignment: Alignment.center,
                  child: Text(
                    initials,
                    style: TextStyle(
                      color: AppColors.white,
                      fontSize: sizes.fontLarge,
                      fontWeight: FontWeight.w800,
                    ),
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
                    '${AppStrings.receiptLabel} · ${receipt.id}',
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
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              AppText(
                                item.name,
                                fontSize: sizes.fontRegular,
                                fontWeight: FontWeight.w600,
                                color: AppColors.darkText,
                              ),
                              AppText(
                                '× ${item.quantity}',
                                fontSize: sizes.fontSmall,
                                color: AppColors.darkGray,
                              ),
                            ],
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

  const _SplitLayout({required this.receipt, required this.template});

  @override
  Widget build(BuildContext context) {
    final sizes = ResponsiveSizes(context);

    return _CardShell(
      template: template,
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
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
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
                  AppText(
                    AppStrings.receiptLabel,
                    fontSize: sizes.fontXSmall,
                    fontWeight: FontWeight.w600,
                    color: AppColors.white.withOpacity(0.7),
                  ),
                  AppText(
                    receipt.id,
                    fontSize: sizes.fontSmall,
                    fontWeight: FontWeight.w700,
                    color: AppColors.white,
                  ),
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
                    _TableHeader(sizes: sizes),
                    ...receipt.lineItems.map(
                      (i) => _TableRow(sizes: sizes, item: i),
                    ),
                    SizedBox(height: sizes.paddingSmall),
                    const Divider(color: AppColors.mediumGray, height: 1),
                    SizedBox(height: sizes.paddingSmall),
                    _SummaryRow(
                      sizes: sizes,
                      label: AppStrings.subtotalLabel,
                      value: receipt.subtotal,
                    ),
                    SizedBox(height: sizes.paddingXSmall),
                    _SummaryRow(
                      sizes: sizes,
                      label: AppStrings.taxLabel,
                      value: receipt.tax,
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

  const _CompactLayout({required this.receipt, required this.template});

  @override
  Widget build(BuildContext context) {
    final sizes = ResponsiveSizes(context);

    return _CardShell(
      template: template,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Container(
            width: double.infinity,
            padding: EdgeInsets.symmetric(
              horizontal: sizes.paddingLarge,
              vertical: sizes.paddingMedium,
            ),
            color: template.headerStart,
            child: Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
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
                AppText(
                  receipt.id,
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
                              flex: 5,
                              child: _label(AppStrings.itemLabel, sizes),
                            ),
                            Expanded(child: _label(AppStrings.qtyLabel, sizes)),
                            Expanded(
                              flex: 3,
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
                                flex: 5,
                                child: AppText(
                                  item.name,
                                  fontSize: sizes.fontSmall,
                                  color: AppColors.darkText,
                                ),
                              ),
                              Expanded(
                                child: AppText(
                                  '${item.quantity}',
                                  fontSize: sizes.fontSmall,
                                  color: AppColors.darkGray,
                                ),
                              ),
                              Expanded(
                                flex: 3,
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
                        SizedBox(height: sizes.paddingXSmall),
                        _SummaryRow(
                          sizes: sizes,
                          label: AppStrings.taxLabel,
                          value: receipt.tax,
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
              SizedBox(height: sizes.paddingXSmall),
              AppText(
                receipt.clientEmail,
                fontSize: sizes.fontSmall,
                color: AppColors.darkGray,
              ),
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

  const _TableHeader({required this.sizes});

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: EdgeInsets.only(bottom: sizes.paddingSmall),
      child: Row(
        children: [
          Expanded(flex: 5, child: _sectionLabel(sizes, AppStrings.itemLabel)),
          Expanded(child: _sectionLabel(sizes, AppStrings.qtyLabel)),
          Expanded(
            flex: 3,
            child: Align(
              alignment: Alignment.centerRight,
              child: _sectionLabel(sizes, AppStrings.amountLabel),
            ),
          ),
        ],
      ),
    );
  }
}

class _TableRow extends StatelessWidget {
  final ResponsiveSizes sizes;
  final ReceiptLineItem item;

  const _TableRow({required this.sizes, required this.item});

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: EdgeInsets.symmetric(vertical: sizes.paddingSmall),
      child: Row(
        children: [
          Expanded(
            flex: 5,
            child: AppText(
              item.name,
              fontSize: sizes.fontRegular,
              fontWeight: FontWeight.w500,
              color: AppColors.darkText,
            ),
          ),
          Expanded(
            child: AppText(
              '${item.quantity}',
              fontSize: sizes.fontRegular,
              color: AppColors.darkGray,
            ),
          ),
          Expanded(
            flex: 3,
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

  const _SummaryRow({
    required this.sizes,
    required this.label,
    required this.value,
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
          color: AppColors.darkText,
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
        AppText(
          total,
          fontSize: sizes.fontXLarge,
          fontWeight: FontWeight.w800,
          color: accent,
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
    final isPaid = receipt.status == ReceiptStatus.paid;

    return Row(
      crossAxisAlignment: CrossAxisAlignment.end,
      children: [
        Expanded(
          child: AppText(
            AppStrings.thankYouMessage,
            fontSize: sizes.fontSmall,
            color: AppColors.darkGray,
          ),
        ),
        if (isPaid && template.showPaidStamp)
          Transform.rotate(
            angle: -0.12,
            child: Container(
              padding: EdgeInsets.symmetric(
                horizontal: sizes.paddingMedium,
                vertical: sizes.paddingSmall,
              ),
              decoration: BoxDecoration(
                border: Border.all(color: template.stampColor, width: 2),
                borderRadius: BorderRadius.circular(8),
              ),
              child: AppText(
                AppStrings.paidStatus.toUpperCase(),
                fontSize: sizes.fontSmall,
                fontWeight: FontWeight.w800,
                color: template.stampColor,
              ),
            ),
          ),
      ],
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
