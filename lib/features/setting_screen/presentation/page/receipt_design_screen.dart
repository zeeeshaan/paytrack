import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:paytrack/core/constants/app_color.dart';
import 'package:paytrack/core/constants/app_strings.dart';
import 'package:paytrack/core/constants/app_text.dart';
import 'package:paytrack/core/receipt_template/receipt_template.dart';
import 'package:paytrack/core/responsive/app_responsive.dart';
import 'package:paytrack/features/receipt_screen/data/models/receipt_item.dart';
import 'package:paytrack/features/receipt_screen/presentation/widgets/receipt_card/receipt_preview_card.dart';
import 'package:paytrack/features/setting_screen/domain/receipt_design_bloc/receipt_design_bloc.dart';
import 'package:paytrack/features/setting_screen/domain/receipt_design_bloc/receipt_design_event.dart';
import 'package:paytrack/features/setting_screen/domain/receipt_design_bloc/receipt_design_state.dart';
import 'package:paytrack/shared/app_widgets/app_button.dart';
import 'package:paytrack/shared/app_widgets/app_toast.dart';
import 'package:paytrack/shared/app_widgets/app_top_bar.dart';

/// Receipt design screen — UI only. Business logic lives in [ReceiptDesignBloc].
class ReceiptDesignScreen extends StatelessWidget {
  const ReceiptDesignScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return BlocProvider(
      create: (_) => ReceiptDesignBloc()..add(const ReceiptDesignStarted()),
      child: const _ReceiptDesignView(),
    );
  }
}

class _ReceiptDesignView extends StatefulWidget {
  const _ReceiptDesignView();

  @override
  State<_ReceiptDesignView> createState() => _ReceiptDesignViewState();
}

class _ReceiptDesignViewState extends State<_ReceiptDesignView> {
  ReceiptTemplate _selectedTemplate = ReceiptTemplate.classic;
  bool _showPaidStamp = true;
  bool _didSyncFromBloc = false;

  ReceiptTemplate get _previewTemplate =>
      _selectedTemplate.copyWith(showPaidStamp: _showPaidStamp);

  void _syncFromBloc(ReceiptDesignState state) {
    if (_didSyncFromBloc &&
        state.status != ReceiptDesignStatus.loaded &&
        state.status != ReceiptDesignStatus.success) {
      return;
    }

    _selectedTemplate = state.selectedTemplate;
    _showPaidStamp = state.selectedTemplate.showPaidStamp;
    _didSyncFromBloc = true;
  }

  void _onSavePressed() {
    context.read<ReceiptDesignBloc>().add(
          ReceiptDesignSaveSubmitted(template: _previewTemplate),
        );
  }

  @override
  Widget build(BuildContext context) {
    final sizes = ResponsiveSizes(context);
    final previewReceipt = ReceiptMockData.items.first;

    return BlocListener<ReceiptDesignBloc, ReceiptDesignState>(
      listenWhen: (previous, current) => previous.status != current.status,
      listener: (context, state) async {
        if (state.status == ReceiptDesignStatus.loaded ||
            state.status == ReceiptDesignStatus.success) {
          setState(() => _syncFromBloc(state));
        }

        if (state.status == ReceiptDesignStatus.success) {
          await AppToast.success(
            context,
            message: AppStrings.receiptDesignSaved,
          );
          if (!context.mounted) return;
          Navigator.of(context).pop();
          return;
        }

        if (state.status == ReceiptDesignStatus.failure) {
          await AppToast.error(
            context,
            message: state.failureMessage ??
                'Failed to save receipt design. Please try again.',
          );
        }
      },
      child: BlocBuilder<ReceiptDesignBloc, ReceiptDesignState>(
        builder: (context, state) {
          if (state.status == ReceiptDesignStatus.loading && !_didSyncFromBloc) {
            return AppPage(
              appBar: AppTopBar(
                title: AppStrings.receiptDesignTitle,
                showBackButton: true,
                centerTitle: true,
              ),
              body: const Center(child: CircularProgressIndicator()),
            );
          }

          return AppPage(
            appBar: AppTopBar(
              title: AppStrings.receiptDesignTitle,
              showBackButton: true,
              centerTitle: true,
            ),
            body: Column(
              children: [
                Expanded(
                  child: SingleChildScrollView(
                    padding: EdgeInsets.all(sizes.paddingMedium),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        AppText(
                          AppStrings.receiptDesignSubtitle,
                          fontSize: sizes.fontRegular,
                          color: AppColors.darkGray,
                        ),
                        SizedBox(height: sizes.paddingMedium),
                        Container(
                          padding: EdgeInsets.all(sizes.paddingMedium),
                          decoration: BoxDecoration(
                            gradient: LinearGradient(
                              colors: [
                                AppColors.primaryDarkest,
                                AppColors.primaryDark,
                              ],
                              begin: Alignment.topLeft,
                              end: Alignment.bottomRight,
                            ),
                            borderRadius: BorderRadius.circular(
                              sizes.cardBorderRadius + 4,
                            ),
                            border: Border.all(
                              color: AppColors.white.withValues(alpha: 0.1),
                            ),
                            boxShadow: [
                              BoxShadow(
                                color: AppColors.primaryBlue.withValues(
                                  alpha: 0.2,
                                ),
                                blurRadius: 24,
                                offset: const Offset(0, 10),
                              ),
                            ],
                          ),
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Row(
                                children: [
                                  Container(
                                    padding: const EdgeInsets.symmetric(
                                      horizontal: 10,
                                      vertical: 4,
                                    ),
                                    decoration: BoxDecoration(
                                      color: AppColors.white.withValues(
                                        alpha: 0.12,
                                      ),
                                      borderRadius: BorderRadius.circular(999),
                                    ),
                                    child: AppText(
                                      'LIVE PREVIEW',
                                      fontSize: sizes.fontXSmall,
                                      fontWeight: FontWeight.w700,
                                      color: AppColors.white.withValues(
                                        alpha: 0.9,
                                      ),
                                    ),
                                  ),
                                ],
                              ),
                              SizedBox(height: sizes.paddingMedium),
                              ReceiptPreviewCard(
                                receipt: previewReceipt,
                                template: _previewTemplate,
                              ),
                            ],
                          ),
                        ),
                        SizedBox(height: sizes.paddingLarge),
                        AppText(
                          AppStrings.chooseTemplateLabel,
                          fontSize: sizes.fontSmall,
                          fontWeight: FontWeight.w600,
                          color: AppColors.primaryBlue,
                        ),
                        SizedBox(height: sizes.paddingSmall),
                        ...ReceiptTemplate.presets.map(_buildTemplateOption),
                        SizedBox(height: sizes.paddingMedium),
                        SwitchListTile(
                          contentPadding: EdgeInsets.zero,
                          value: _showPaidStamp,
                          activeThumbColor: AppColors.primaryBlue,
                          title: AppText(
                            AppStrings.showPaidStampLabel,
                            fontSize: sizes.fontRegular,
                            fontWeight: FontWeight.w600,
                            color: AppColors.darkText,
                          ),
                          subtitle: AppText(
                            AppStrings.showPaidStampHint,
                            fontSize: sizes.fontSmall,
                            color: AppColors.darkGray,
                          ),
                          onChanged: state.isLoading
                              ? null
                              : (value) {
                                  setState(() => _showPaidStamp = value);
                                },
                        ),
                      ],
                    ),
                  ),
                ),
                Padding(
                  padding: EdgeInsets.fromLTRB(
                    sizes.paddingMedium,
                    sizes.paddingMedium,
                    sizes.paddingMedium,
                    sizes.paddingLarge,
                  ),
                  child: AppButton(
                    text: AppStrings.saveReceiptDesign,
                    width: double.infinity,
                    isLoading: state.isLoading,
                    isEnabled: !state.isLoading,
                    onPressed: state.isLoading ? null : _onSavePressed,
                  ),
                ),
              ],
            ),
          );
        },
      ),
    );
  }

  Widget _buildTemplateOption(ReceiptTemplate template) {
    final sizes = ResponsiveSizes(context);
    final isSelected = _selectedTemplate.layout == template.layout;

    return Padding(
      padding: EdgeInsets.only(bottom: sizes.paddingSmall),
      child: Material(
        color: Colors.transparent,
        child: InkWell(
          onTap: () {
            setState(() {
              _selectedTemplate = template.copyWith(
                showPaidStamp: _showPaidStamp,
              );
            });
          },
          borderRadius: BorderRadius.circular(sizes.cardBorderRadius + 2),
          child: AnimatedContainer(
            duration: const Duration(milliseconds: 220),
            curve: Curves.easeOutCubic,
            padding: EdgeInsets.all(isSelected ? 2 : 1),
            decoration: BoxDecoration(
              borderRadius: BorderRadius.circular(sizes.cardBorderRadius + 2),
              gradient: isSelected
                  ? const LinearGradient(
                      colors: [
                        AppColors.primaryBlue,
                        AppColors.emeraldGreen,
                      ],
                    )
                  : null,
              color: isSelected ? null : AppColors.mediumGray,
              boxShadow: isSelected
                  ? [
                      BoxShadow(
                        color: AppColors.primaryBlue.withValues(alpha: 0.28),
                        blurRadius: 16,
                        offset: const Offset(0, 6),
                      ),
                    ]
                  : null,
            ),
            child: Container(
              padding: EdgeInsets.all(sizes.paddingMedium),
              decoration: BoxDecoration(
                color: isSelected
                    ? AppColors.white
                    : AppColors.lightGray,
                borderRadius: BorderRadius.circular(
                  sizes.cardBorderRadius + 1,
                ),
              ),
              child: Row(
                children: [
                  _LayoutThumbnail(
                    template: template,
                    isSelected: isSelected,
                  ),
                  SizedBox(width: sizes.paddingMedium),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Row(
                          children: [
                            Expanded(
                              child: AppText(
                                template.name,
                                fontSize: sizes.fontRegular,
                                fontWeight: FontWeight.w700,
                                color: AppColors.darkText,
                              ),
                            ),
                            if (isSelected)
                              Container(
                                padding: const EdgeInsets.symmetric(
                                  horizontal: 8,
                                  vertical: 3,
                                ),
                                decoration: BoxDecoration(
                                  color: AppColors.primaryBlue.withValues(
                                    alpha: 0.12,
                                  ),
                                  borderRadius: BorderRadius.circular(999),
                                ),
                                child: AppText(
                                  'Selected',
                                  fontSize: sizes.fontXSmall,
                                  fontWeight: FontWeight.w700,
                                  color: AppColors.primaryBlue,
                                ),
                              ),
                          ],
                        ),
                        SizedBox(height: sizes.paddingXSmall),
                        AppText(
                          template.description,
                          fontSize: sizes.fontSmall,
                          color: AppColors.darkGray,
                        ),
                      ],
                    ),
                  ),
                  if (isSelected)
                    Container(
                      width: 28,
                      height: 28,
                      decoration: const BoxDecoration(
                        color: AppColors.primaryBlue,
                        shape: BoxShape.circle,
                      ),
                      child: const Icon(
                        Icons.check_rounded,
                        color: AppColors.white,
                        size: 18,
                      ),
                    ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}

class _LayoutThumbnail extends StatelessWidget {
  const _LayoutThumbnail({
    required this.template,
    this.isSelected = false,
  });

  final ReceiptTemplate template;
  final bool isSelected;

  @override
  Widget build(BuildContext context) {
    return Container(
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(10),
        boxShadow: isSelected
            ? [
                BoxShadow(
                  color: template.accentColor.withValues(alpha: 0.35),
                  blurRadius: 8,
                  offset: const Offset(0, 3),
                ),
              ]
            : null,
      ),
      child: SizedBox(
        width: 52,
        height: 60,
        child: switch (template.layout) {
        ReceiptLayoutType.classicGradient => _thumb(
          top: _gradientBar(template.headerStart, template.headerEnd),
          body: _lines(3),
        ),
        ReceiptLayoutType.modernClean => _thumb(
          top: Column(
            children: [
              Container(height: 8, color: AppColors.mediumGray),
              Container(height: 3, color: template.accentColor),
            ],
          ),
          body: _cardLines(),
        ),
        ReceiptLayoutType.boldCentered => _thumb(
          top: Column(
            children: [
              Container(
                width: 16,
                height: 16,
                decoration: BoxDecoration(
                  color: template.accentColor,
                  shape: BoxShape.circle,
                ),
              ),
              const SizedBox(height: 4),
              Container(height: 4, width: 28, color: AppColors.mediumGray),
            ],
          ),
          body: _lines(2),
        ),
        ReceiptLayoutType.splitSidebar => _thumb(
          top: Row(
            children: [
              Container(width: 14, color: template.headerStart),
              Expanded(child: _lines(2)),
            ],
          ),
          body: const SizedBox(),
        ),
        ReceiptLayoutType.compactInvoice => _thumb(
          top: Container(height: 12, color: template.headerStart),
          body: Container(
            decoration: BoxDecoration(
              border: Border.all(color: AppColors.mediumGray),
            ),
            child: _lines(2),
          ),
        ),
      },
      ),
    );
  }

  Widget _thumb({required Widget top, required Widget body}) {
    return Container(
      decoration: BoxDecoration(
        color: AppColors.white,
        borderRadius: BorderRadius.circular(8),
        border: Border.all(color: AppColors.mediumGray),
      ),
      clipBehavior: Clip.antiAlias,
      child: Column(
        children: [
          Padding(padding: const EdgeInsets.all(4), child: top),
          Expanded(
            child: Padding(
              padding: const EdgeInsets.fromLTRB(4, 0, 4, 4),
              child: body,
            ),
          ),
        ],
      ),
    );
  }

  Widget _gradientBar(Color start, Color end) {
    return Container(
      height: 14,
      decoration: BoxDecoration(
        gradient: LinearGradient(colors: [start, end]),
        borderRadius: BorderRadius.circular(2),
      ),
    );
  }

  Widget _lines(int count) {
    return Column(
      children: List.generate(
        count,
        (index) => Padding(
          padding: const EdgeInsets.only(bottom: 3),
          child: Container(
            height: 3,
            width: double.infinity,
            color: AppColors.mediumGray,
          ),
        ),
      ),
    );
  }

  Widget _cardLines() {
    return Column(
      children: [
        Container(
          height: 10,
          decoration: BoxDecoration(
            color: AppColors.lightGray,
            borderRadius: BorderRadius.circular(2),
          ),
        ),
        const SizedBox(height: 3),
        Container(
          height: 10,
          decoration: BoxDecoration(
            color: AppColors.lightGray,
            borderRadius: BorderRadius.circular(2),
          ),
        ),
      ],
    );
  }
}
