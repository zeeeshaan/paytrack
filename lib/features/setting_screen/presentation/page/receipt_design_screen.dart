import 'package:flutter/material.dart';
import 'package:paytrack/core/constants/app_color.dart';
import 'package:paytrack/core/constants/app_strings.dart';
import 'package:paytrack/core/constants/app_text.dart';
import 'package:paytrack/core/receipt_template/receipt_template.dart';
import 'package:paytrack/core/receipt_template/receipt_template_store.dart';
import 'package:paytrack/core/responsive/app_responsive.dart';
import 'package:paytrack/features/receipt_screen/data/models/receipt_item.dart';
import 'package:paytrack/features/receipt_screen/presentation/widgets/receipt_card/receipt_preview_card.dart';
import 'package:paytrack/shared/app_widgets/app_button.dart';
import 'package:paytrack/shared/app_widgets/app_toast.dart';
import 'package:paytrack/shared/app_widgets/app_top_bar.dart';

class ReceiptDesignScreen extends StatefulWidget {
  const ReceiptDesignScreen({super.key});

  @override
  State<ReceiptDesignScreen> createState() => _ReceiptDesignScreenState();
}

class _ReceiptDesignScreenState extends State<ReceiptDesignScreen> {
  late ReceiptTemplate _selectedTemplate;
  late bool _showPaidStamp;

  @override
  void initState() {
    super.initState();
    final current = ReceiptTemplateStore.instance.current;
    _selectedTemplate = current;
    _showPaidStamp = current.showPaidStamp;
  }

  ReceiptTemplate get _previewTemplate =>
      _selectedTemplate.copyWith(showPaidStamp: _showPaidStamp);

  void _saveTemplate() {
    ReceiptTemplateStore.instance.update(_previewTemplate);
    AppToast.success(context, message: AppStrings.receiptDesignSaved);
    Navigator.of(context).pop();
  }

  @override
  Widget build(BuildContext context) {
    final sizes = ResponsiveSizes(context);
    final previewReceipt = ReceiptMockData.items.first;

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
                      color: AppColors.primaryDarkest,
                      borderRadius: BorderRadius.circular(
                        sizes.cardBorderRadius,
                      ),
                    ),
                    child: ReceiptPreviewCard(
                      receipt: previewReceipt,
                      template: _previewTemplate,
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
                    onChanged: (value) {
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
              onPressed: _saveTemplate,
            ),
          ),
        ],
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
          borderRadius: BorderRadius.circular(sizes.cardBorderRadius),
          child: Container(
            padding: EdgeInsets.all(sizes.paddingMedium),
            decoration: BoxDecoration(
              color: isSelected
                  ? AppColors.primaryBlue.withOpacity(0.08)
                  : AppColors.lightGray,
              borderRadius: BorderRadius.circular(sizes.cardBorderRadius),
              border: Border.all(
                color: isSelected
                    ? AppColors.primaryBlue
                    : AppColors.mediumGray,
                width: isSelected ? 1.5 : 1,
              ),
            ),
            child: Row(
              children: [
                _LayoutThumbnail(template: template),
                SizedBox(width: sizes.paddingMedium),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      AppText(
                        template.name,
                        fontSize: sizes.fontRegular,
                        fontWeight: FontWeight.w600,
                        color: AppColors.darkText,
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
                  const Icon(
                    Icons.check_circle_rounded,
                    color: AppColors.primaryBlue,
                  ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

class _LayoutThumbnail extends StatelessWidget {
  final ReceiptTemplate template;

  const _LayoutThumbnail({required this.template});

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      width: 48,
      height: 56,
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
        (i) => Padding(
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
