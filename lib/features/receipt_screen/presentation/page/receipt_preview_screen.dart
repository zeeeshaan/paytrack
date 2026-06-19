import 'dart:io';

import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:paytrack/core/constants/app_color.dart';
import 'package:paytrack/core/constants/app_strings.dart';
import 'package:paytrack/core/error/error_handler.dart';
import 'package:paytrack/core/services/receipt/receipt_export_coordinator.dart';
import 'package:paytrack/core/responsive/app_responsive.dart';
import 'package:paytrack/features/home_screen/domain/home_bloc/home_bloc.dart';
import 'package:paytrack/features/home_screen/domain/home_bloc/home_event.dart';
import 'package:paytrack/features/receipt_screen/data/models/create_receipt_request.dart';
import 'package:paytrack/features/receipt_screen/data/models/receipt_item.dart';
import 'package:paytrack/features/receipt_screen/data/repo/receipt_repository.dart';
import 'package:paytrack/features/receipt_screen/domain/receipt_list_bloc/receipt_list_bloc.dart';
import 'package:paytrack/features/receipt_screen/domain/receipt_list_bloc/receipt_list_event.dart';
import 'package:paytrack/features/receipt_screen/presentation/widgets/receipt_card/receipt_preview_card.dart';
import 'package:paytrack/features/receipt_screen/presentation/widgets/share_sheet/receipt_share_sheet.dart';
import 'package:paytrack/shared/app_widgets/app_button.dart';
import 'package:paytrack/shared/app_widgets/app_toast.dart';
import 'package:paytrack/shared/app_widgets/app_top_bar.dart';
import 'package:screenshot/screenshot.dart';

class ReceiptPreviewScreen extends StatefulWidget {
  final ReceiptItem receipt;
  final VoidCallback? onReceiptSaved;

  const ReceiptPreviewScreen({
    super.key,
    required this.receipt,
    this.onReceiptSaved,
  });

  @override
  State<ReceiptPreviewScreen> createState() => _ReceiptPreviewScreenState();
}

class _ReceiptPreviewScreenState extends State<ReceiptPreviewScreen> {
  final ScreenshotController _screenshotController = ScreenshotController();
  final GlobalKey _shareAnchorKey = GlobalKey();
  final ReceiptExportCoordinator _exportCoordinator =
      ReceiptExportCoordinator.instance;
  final ReceiptRepository _receiptRepository = ReceiptRepository();

  ReceiptItem? _savedReceipt;
  bool _isBusy = false;
  bool _hideReceiptNumberForShare = false;

  ReceiptItem get _currentReceipt => _savedReceipt ?? widget.receipt;

  bool get _needsSave => _currentReceipt.dbId == null;

  bool get _wasSaved => _savedReceipt != null;

  void _notifyReceiptSaved() {
    widget.onReceiptSaved?.call();

    try {
      context.read<HomeBloc>().add(const HomeRefresh());
      context.read<ReceiptListBloc>().add(const ReceiptListRefresh());
    } catch (_) {}
  }

  void _closePreview() {
    Navigator.of(context).pop(_wasSaved);
  }

  Future<ReceiptItem> _ensureSaved({bool refreshLists = false}) async {
    final current = _currentReceipt;
    if (current.dbId != null) return current;

    final request = CreateReceiptRequest.fromReceiptItem(current);
    final saved = await _receiptRepository.createReceipt(request);

    if (mounted) {
      setState(() => _savedReceipt = saved);
    }

    if (refreshLists) {
      _notifyReceiptSaved();
    }

    return saved;
  }

  Future<void> _runBusy(
    Future<void> Function() action, {
    String? successMessage,
  }) async {
    if (_isBusy) return;

    setState(() => _isBusy = true);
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
        setState(() => _isBusy = false);
      }
    }
  }

  Rect? _shareOrigin() {
    final box = _shareAnchorKey.currentContext?.findRenderObject() as RenderBox?;
    if (box == null || !box.hasSize) return null;
    return box.localToGlobal(Offset.zero) & box.size;
  }

  Future<void> _saveReceipt() async {
    await _runBusy(
      () async {
        await _ensureSaved(refreshLists: true);
        if (mounted) {
          Navigator.of(context).pop(true);
        }
      },
      successMessage: AppStrings.receiptSaved,
    );
  }

  Future<void> _captureAndShare(
    Future<void> Function() shareAction,
  ) async {
    setState(() => _hideReceiptNumberForShare = true);
    await WidgetsBinding.instance.endOfFrame;
    try {
      await shareAction();
    } finally {
      if (mounted) {
        setState(() => _hideReceiptNumberForShare = false);
      }
    }
  }

  Future<void> _openShareOptions() async {
    final action = await ReceiptShareSheet.show(context);
    if (!mounted || action == null) return;

    final shareOrigin = _shareOrigin();

    await _runBusy(() async {
      final receipt = await _ensureSaved(refreshLists: true);

      await _captureAndShare(() async {
        switch (action) {
          case ReceiptShareAction.shareImage:
            await _exportCoordinator.shareAsImage(
              receipt: receipt,
              screenshotController: _screenshotController,
              sharePositionOrigin: shareOrigin,
            );
          case ReceiptShareAction.sharePdf:
            await _exportCoordinator.shareAsPdf(
              receipt: receipt,
              screenshotController: _screenshotController,
              sharePositionOrigin: shareOrigin,
            );
        }
      });
    });
  }

  Future<void> _downloadPdf() async {
    await _runBusy(() async {
      final receipt = await _ensureSaved(refreshLists: true);

      await _exportCoordinator.downloadPdf(
        receipt: receipt,
        screenshotController: _screenshotController,
        sharePositionOrigin: _shareOrigin(),
      );

      if (mounted && !Platform.isIOS) {
        AppToast.success(context, message: AppStrings.receiptPdfSaved);
      }
    });
  }

  @override
  Widget build(BuildContext context) {
    final sizes = ResponsiveSizes(context);
    final receipt = _currentReceipt;

    return AppPage(
      backgroundColor: AppColors.primaryDarkest,
      appBar: AppTopBar(
        title: AppStrings.receiptPreviewTitle,
        showBackButton: true,
        centerTitle: true,
        onBack: _isBusy ? null : _closePreview,
        actions: [
          AppTopBarIconButton(
            icon: Icons.close_rounded,
            onTap: _isBusy ? () {} : _closePreview,
          ),
          Padding(
            key: _shareAnchorKey,
            padding: EdgeInsets.only(
              left: sizes.paddingXSmall,
              right: sizes.paddingSmall,
            ),
            child: AppTopBarIconButton(
              icon: Icons.ios_share_rounded,
              onTap: _isBusy ? () {} : _openShareOptions,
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
                child: ReceiptPreviewCard(
                  receipt: receipt,
                  showReceiptNumber: !_hideReceiptNumberForShare,
                ),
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
            child: Column(
              children: [
                if (_needsSave) ...[
                  AppButton(
                    text: AppStrings.saveReceipt,
                    type: ButtonType.success,
                    isLoading: _isBusy,
                    prefixIcon: const Icon(
                      Icons.save_rounded,
                      color: AppColors.white,
                      size: 18,
                    ),
                    onPressed: _saveReceipt,
                  ),
                  SizedBox(height: sizes.paddingMedium),
                ],
                Row(
                  children: [
                    Expanded(
                      child: AppButton(
                        text: AppStrings.shareButton,
                        type: ButtonType.primary,
                        customBackgroundColor: AppColors.primaryDark,
                        isLoading: _isBusy,
                        onPressed: _openShareOptions,
                      ),
                    ),
                    SizedBox(width: sizes.paddingMedium),
                    Expanded(
                      child: AppButton(
                        text: AppStrings.downloadPdfButton,
                        type: ButtonType.success,
                        isLoading: _isBusy,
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
              ],
            ),
          ),
        ],
      ),
    );
  }
}
