import 'package:flutter/material.dart';
import 'package:paytrack/core/constants/app_color.dart';

enum ReceiptLayoutType {
  classicGradient,
  modernClean,
  boldCentered,
  splitSidebar,
  compactInvoice,
}

class ReceiptTemplate {
  const ReceiptTemplate({
    required this.layout,
    required this.name,
    required this.description,
    required this.headerStart,
    required this.headerEnd,
    required this.accentColor,
    required this.stampColor,
    required this.cardRadius,
    required this.showPaidStamp,
  });

  final ReceiptLayoutType layout;
  final String name;
  final String description;
  final Color headerStart;
  final Color headerEnd;
  final Color accentColor;
  final Color stampColor;
  final double cardRadius;
  final bool showPaidStamp;

  ReceiptTemplate copyWith({
    ReceiptLayoutType? layout,
    String? name,
    String? description,
    Color? headerStart,
    Color? headerEnd,
    Color? accentColor,
    Color? stampColor,
    double? cardRadius,
    bool? showPaidStamp,
  }) {
    return ReceiptTemplate(
      layout: layout ?? this.layout,
      name: name ?? this.name,
      description: description ?? this.description,
      headerStart: headerStart ?? this.headerStart,
      headerEnd: headerEnd ?? this.headerEnd,
      accentColor: accentColor ?? this.accentColor,
      stampColor: stampColor ?? this.stampColor,
      cardRadius: cardRadius ?? this.cardRadius,
      showPaidStamp: showPaidStamp ?? this.showPaidStamp,
    );
  }

  static const ReceiptTemplate classic = ReceiptTemplate(
    layout: ReceiptLayoutType.classicGradient,
    name: 'Classic Gradient',
    description: 'Gradient header with table layout',
    headerStart: AppColors.primaryBlue,
    headerEnd: AppColors.primaryDark,
    accentColor: AppColors.primaryBlue,
    stampColor: AppColors.success,
    cardRadius: 16,
    showPaidStamp: true,
  );

  static const ReceiptTemplate modern = ReceiptTemplate(
    layout: ReceiptLayoutType.modernClean,
    name: 'Modern Clean',
    description: 'Minimal white header with item cards',
    headerStart: AppColors.white,
    headerEnd: AppColors.white,
    accentColor: AppColors.primaryBlue,
    stampColor: AppColors.primaryBlue,
    cardRadius: 20,
    showPaidStamp: true,
  );

  static const ReceiptTemplate bold = ReceiptTemplate(
    layout: ReceiptLayoutType.boldCentered,
    name: 'Bold Centered',
    description: 'Centered branding with stacked items',
    headerStart: AppColors.emeraldGreen,
    headerEnd: AppColors.primaryDark,
    accentColor: AppColors.emeraldGreen,
    stampColor: AppColors.emeraldGreen,
    cardRadius: 24,
    showPaidStamp: true,
  );

  static const ReceiptTemplate split = ReceiptTemplate(
    layout: ReceiptLayoutType.splitSidebar,
    name: 'Split Sidebar',
    description: 'Side panel with business info',
    headerStart: AppColors.currencyPKR,
    headerEnd: AppColors.primaryBlue,
    accentColor: AppColors.currencyPKR,
    stampColor: AppColors.currencyPKR,
    cardRadius: 16,
    showPaidStamp: true,
  );

  static const ReceiptTemplate compact = ReceiptTemplate(
    layout: ReceiptLayoutType.compactInvoice,
    name: 'Compact Invoice',
    description: 'Dense invoice table with summary box',
    headerStart: AppColors.primaryDark,
    headerEnd: AppColors.primaryDarkest,
    accentColor: AppColors.amberGold,
    stampColor: AppColors.warning,
    cardRadius: 12,
    showPaidStamp: true,
  );

  static List<ReceiptTemplate> get presets => [
    classic,
    modern,
    bold,
    split,
    compact,
  ];

  static ReceiptTemplate fromLayout(ReceiptLayoutType layout) {
    return presets.firstWhere((template) => template.layout == layout);
  }

  /// Stored in Supabase `user_preferences` as the default receipt design.
  Map<String, dynamic> toPreferencesJson() {
    return {
      'receipt_layout': layout.name,
      'show_paid_stamp': showPaidStamp,
    };
  }

  /// Restores template from Supabase `user_preferences` row.
  factory ReceiptTemplate.fromPreferencesJson(Map<String, dynamic> json) {
    final layoutName =
        json['receipt_layout'] as String? ?? ReceiptLayoutType.classicGradient.name;
    final showPaidStamp = json['show_paid_stamp'] as bool? ?? true;

    final layout = ReceiptLayoutType.values.firstWhere(
      (value) => value.name == layoutName,
      orElse: () => ReceiptLayoutType.classicGradient,
    );

    return ReceiptTemplate.fromLayout(layout).copyWith(showPaidStamp: showPaidStamp);
  }
}
