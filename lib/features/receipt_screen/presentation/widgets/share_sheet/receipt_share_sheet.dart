import 'dart:io';

import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';
import 'package:paytrack/core/constants/app_color.dart';
import 'package:paytrack/core/constants/app_strings.dart';
import 'package:paytrack/core/constants/app_text.dart';
import 'package:paytrack/core/responsive/app_responsive.dart';

enum ReceiptShareAction {
  shareImage,
  sharePdf,
}

class ReceiptShareSheet {
  ReceiptShareSheet._();

  static Future<ReceiptShareAction?> show(BuildContext context) {
    if (Platform.isIOS) {
      return _showCupertinoSheet(context);
    }
    return _showMaterialSheet(context);
  }

  static Future<ReceiptShareAction?> _showCupertinoSheet(
    BuildContext context,
  ) {
    return showCupertinoModalPopup<ReceiptShareAction>(
      context: context,
      builder: (sheetContext) {
        return CupertinoActionSheet(
          title: Text(
            AppStrings.shareReceiptTitle,
            style: const TextStyle(
              fontSize: 13,
              fontWeight: FontWeight.w600,
              color: CupertinoColors.secondaryLabel,
            ),
          ),
          actions: [
            CupertinoActionSheetAction(
              onPressed: () => Navigator.of(sheetContext).pop(
                ReceiptShareAction.sharePdf,
              ),
              child: const Text(AppStrings.shareAsPdf),
            ),
            CupertinoActionSheetAction(
              onPressed: () => Navigator.of(sheetContext).pop(
                ReceiptShareAction.shareImage,
              ),
              child: const Text(AppStrings.shareAsImage),
            ),
          ],
          cancelButton: CupertinoActionSheetAction(
            isDefaultAction: true,
            onPressed: () => Navigator.of(sheetContext).pop(),
            child: const Text(AppStrings.cancelButton),
          ),
        );
      },
    );
  }

  static Future<ReceiptShareAction?> _showMaterialSheet(BuildContext context) {
    return showModalBottomSheet<ReceiptShareAction>(
      context: context,
      backgroundColor: AppColors.white,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
      ),
      builder: (sheetContext) {
        final sizes = ResponsiveSizes(sheetContext);

        return SafeArea(
          child: Padding(
            padding: EdgeInsets.fromLTRB(
              sizes.paddingMedium,
              sizes.paddingSmall,
              sizes.paddingMedium,
              sizes.paddingMedium,
            ),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                AppText(
                  AppStrings.shareReceiptTitle,
                  fontSize: sizes.fontMedium,
                  fontWeight: FontWeight.w700,
                  color: AppColors.darkText,
                ),
                SizedBox(height: sizes.paddingSmall),
                _ShareOptionTile(
                  icon: Icons.picture_as_pdf_outlined,
                  label: AppStrings.shareAsPdf,
                  onTap: () => Navigator.of(sheetContext).pop(
                    ReceiptShareAction.sharePdf,
                  ),
                ),
                _ShareOptionTile(
                  icon: Icons.image_outlined,
                  label: AppStrings.shareAsImage,
                  onTap: () => Navigator.of(sheetContext).pop(
                    ReceiptShareAction.shareImage,
                  ),
                ),
              ],
            ),
          ),
        );
      },
    );
  }
}

class _ShareOptionTile extends StatelessWidget {
  final IconData icon;
  final String label;
  final VoidCallback onTap;

  const _ShareOptionTile({
    required this.icon,
    required this.label,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    final sizes = ResponsiveSizes(context);

    return ListTile(
      contentPadding: EdgeInsets.zero,
      leading: Icon(icon, color: AppColors.primaryBlue),
      title: AppText(
        label,
        fontSize: sizes.fontRegular,
        fontWeight: FontWeight.w600,
        color: AppColors.darkText,
      ),
      onTap: onTap,
    );
  }
}
