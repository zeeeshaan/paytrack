import 'package:flutter/material.dart';

/// How receipts are created and displayed for this user.
enum ReceiptMode {
  developer,
  agency,
  retail;

  String get storageValue => name;

  String get title => switch (this) {
        ReceiptMode.developer => 'Freelancer / Developer',
        ReceiptMode.agency => 'Agency Owner',
        ReceiptMode.retail => 'Retail / Shop',
      };

  String get shortTitle => switch (this) {
        ReceiptMode.developer => 'Developer',
        ReceiptMode.agency => 'Agency',
        ReceiptMode.retail => 'Retail',
      };

  String get description => switch (this) {
        ReceiptMode.developer =>
          'Client name, purpose, total, paid & remaining amount',
        ReceiptMode.agency =>
          'Agency branding, client company, project & payment',
        ReceiptMode.retail =>
          'Shop receipt with products, quantity & unit price',
      };

  IconData get icon => switch (this) {
        ReceiptMode.developer => Icons.code_rounded,
        ReceiptMode.agency => Icons.groups_rounded,
        ReceiptMode.retail => Icons.storefront_rounded,
      };

  static ReceiptMode? fromStorage(String? value) {
    if (value == null || value.isEmpty) return null;
    for (final mode in ReceiptMode.values) {
      if (mode.name == value) return mode;
    }
    return null;
  }
}
