import 'dart:io';

import 'package:flutter/material.dart';
import 'package:paytrack/core/constants/app_color.dart';
import 'package:paytrack/core/constants/app_strings.dart';
import 'package:paytrack/core/error/error_handler.dart';
import 'package:paytrack/core/services/receipt/receipt_export_coordinator.dart';
import 'package:paytrack/core/responsive/app_responsive.dart';
import 'package:paytrack/features/receipt_screen/data/models/receipt_item.dart';
import 'package:paytrack/features/receipt_screen/presentation/widgets/receipt_card/receipt_preview_card.dart';
import 'package:paytrack/features/receipt_screen/presentation/widgets/share_sheet/receipt_share_sheet.dart';
import 'package:paytrack/shared/app_widgets/app_button.dart';
import 'package:paytrack/shared/app_widgets/app_toast.dart';
import 'package:paytrack/shared/app_widgets/app_top_bar.dart';
import 'package:screenshot/screenshot.dart';

class ReceiptPreviewScreen extends StatefulWidget {
  final ReceiptItem receipt;

  const ReceiptPreviewScreen({super.key, required this.receipt});

  @override
  State<ReceiptPreviewScreen> createState() => _ReceiptPreviewScreenState();
}

class _ReceiptPreviewScreenState extends State<ReceiptPreviewScreen> {
  final ScreenshotController _screenshotController = ScreenshotController();
  final GlobalKey _shareAnchorKey = GlobalKey();
  final ReceiptExportCoordinator _exportCoordinator =
      ReceiptExportCoordinator.instance;
  bool _isExporting = false;

  ReceiptItem get receipt => widget.receipt;

  Future<void> _runExport(
    Future<void> Function() action, {
    String? successMessage,
  }) async {
    if (_isExporting) return;

    setState(() => _isExporting = true);
    try {
      await action();
      if (successMessage != null && mounted) {
        AppToast.success(context, message: successMessage);
      }
    } catch (error, stackTrace) {
      if (mounted) {
        AppToast.error(
          context,
          message: ErrorHandler.handle(error, stackTrace).message,
        );
      }
    } finally {
      if (mounted) {
        setState(() => _isExporting = false);
      }
    }
  }

  Rect? _shareOrigin() {
    final box = _shareAnchorKey.currentContext?.findRenderObject() as RenderBox?;
    if (box == null || !box.hasSize) return null;
    return box.localToGlobal(Offset.zero) & box.size;
  }

  Future<void> _openShareOptions() async {
    final action = await ReceiptShareSheet.show(context);
    if (!mounted || action == null) return;

    final shareOrigin = _shareOrigin();

    switch (action) {
      case ReceiptShareAction.shareImage:
        await _runExport(
          () => _exportCoordinator.shareAsImage(
            receipt: receipt,
            screenshotController: _screenshotController,
            sharePositionOrigin: shareOrigin,
          ),
        );
      case ReceiptShareAction.sharePdf:
        await _runExport(
          () => _exportCoordinator.shareAsPdf(
            receipt: receipt,
            screenshotController: _screenshotController,
            sharePositionOrigin: shareOrigin,
          ),
        );
    }
  }

  Future<void> _downloadPdf() async {
    await _runExport(
      () => _exportCoordinator.downloadPdf(
        receipt: receipt,
        screenshotController: _screenshotController,
        sharePositionOrigin: _shareOrigin(),
      ),
      successMessage:
          Platform.isIOS ? null : AppStrings.receiptPdfSaved,
    );
  }

  @override
  Widget build(BuildContext context) {
    final sizes = ResponsiveSizes(context);

    return AppPage(
      backgroundColor: AppColors.primaryDarkest,
      appBar: AppTopBar(
        title: AppStrings.receiptPreviewTitle,
        showBackButton: true,
        centerTitle: true,
        actions: [
          Padding(
            key: _shareAnchorKey,
            padding: EdgeInsets.only(right: sizes.paddingSmall),
            child: AppTopBarIconButton(
              icon: Icons.ios_share_rounded,
              onTap: _isExporting ? () {} : _openShareOptions,
            ),
          ),
        ],
      ),
      body: Column(
        children: [
          Expanded(
            child: SingleChildScrollView(
              padding: EdgeInsets.fromLTRB(
                sizes.paddingMedium,
                sizes.paddingSmall,
                sizes.paddingMedium,
                sizes.paddingMedium,
              ),
              child: Screenshot(
                controller: _screenshotController,
                child: ReceiptPreviewCard(receipt: receipt),
              ),
            ),
          ),
          Container(
            padding: EdgeInsets.fromLTRB(
              sizes.paddingMedium,
              sizes.paddingMedium,
              sizes.paddingMedium,
              sizes.paddingLarge,
            ),
            decoration: BoxDecoration(
              color: AppColors.primaryDarkest,
              border: Border(
                top: BorderSide(
                  color: AppColors.white.withValues(alpha: 0.08),
                ),
              ),
            ),
            child: Row(
              children: [
                Expanded(
                  child: AppButton(
                    text: AppStrings.shareButton,
                    type: ButtonType.primary,
                    customBackgroundColor: AppColors.primaryDark,
                    isLoading: _isExporting,
                    onPressed: _openShareOptions,
                  ),
                ),
                SizedBox(width: sizes.paddingMedium),
                Expanded(
                  child: AppButton(
                    text: AppStrings.downloadPdfButton,
                    type: ButtonType.success,
                    isLoading: _isExporting,
                    prefixIcon: const Icon(
                      Icons.download_rounded,
                      color: AppColors.white,
                      size: 18,
                    ),
                    onPressed: _downloadPdf,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
