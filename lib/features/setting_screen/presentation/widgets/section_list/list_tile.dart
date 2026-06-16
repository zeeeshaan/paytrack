import 'package:flutter/material.dart';
import 'package:paytrack/core/constants/app_color.dart';
import 'package:paytrack/core/responsive/app_responsive.dart';
import 'package:paytrack/core/constants/app_text.dart';

class SettingGroup extends StatelessWidget {
  final List<Widget> children;

  const SettingGroup({super.key, required this.children});

  @override
  Widget build(BuildContext context) {
    final sizes = ResponsiveSizes(context);

    return Container(
      width: double.infinity,
      decoration: BoxDecoration(
        color: AppColors.lightGray,
        borderRadius: BorderRadius.circular(sizes.cardBorderRadius),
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
        mainAxisSize: MainAxisSize.min,
        children: _withDividers(children),
      ),
    );
  }

  List<Widget> _withDividers(List<Widget> items) {
    if (items.isEmpty) return items;

    final result = <Widget>[];
    for (var i = 0; i < items.length; i++) {
      result.add(items[i]);
      if (i < items.length - 1) {
        result.add(
          const Divider(
            height: 1,
            thickness: 1,
            color: AppColors.mediumGray,
            indent: 16,
            endIndent: 16,
          ),
        );
      }
    }
    return result;
  }
}

class SettingListTile extends StatelessWidget {
  final String title;
  final String value;
  final VoidCallback? onTap;
  final IconData? leadingIcon;

  const SettingListTile({
    super.key,
    required this.title,
    required this.value,
    this.onTap,
    this.leadingIcon,
  });

  @override
  Widget build(BuildContext context) {
    final sizes = ResponsiveSizes(context);

    return Material(
      color: Colors.transparent,
      child: InkWell(
        onTap: onTap,
        child: Padding(
          padding: EdgeInsets.symmetric(
            horizontal: sizes.paddingMedium,
            vertical: sizes.paddingMedium,
          ),
          child: Row(
            children: [
              if (leadingIcon != null) ...[
                Container(
                  width: 36,
                  height: 36,
                  decoration: BoxDecoration(
                    color: AppColors.white,
                    borderRadius: BorderRadius.circular(10),
                    border: Border.all(color: AppColors.mediumGray),
                  ),
                  child: Icon(
                    leadingIcon,
                    size: sizes.fontMedium,
                    color: AppColors.primaryBlue,
                  ),
                ),
                SizedBox(width: sizes.paddingMedium),
              ],
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    AppText(
                      title,
                      fontSize: sizes.fontSmall,
                      fontWeight: FontWeight.w500,
                      color: AppColors.darkGray,
                    ),
                    SizedBox(height: sizes.paddingXSmall),
                    AppText(
                      value,
                      fontSize: sizes.fontRegular,
                      fontWeight: FontWeight.w600,
                      color: AppColors.darkText,
                      maxLines: 2,
                    ),
                  ],
                ),
              ),
              SizedBox(width: sizes.paddingSmall),
              Icon(
                Icons.chevron_right_rounded,
                color: AppColors.darkGray,
                size: sizes.fontXLarge,
              ),
            ],
          ),
        ),
      ),
    );
  }
}
