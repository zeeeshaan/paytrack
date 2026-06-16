import 'package:flutter/material.dart';
import '../../../../../core/constants/app_color.dart';
import '../../../../../core/responsive/app_responsive.dart';

class BusinessPreviewCard extends StatelessWidget {
  final String businessName;
  final String businessEmail;
  final String initials;
  final Color avatarColor;

  const BusinessPreviewCard({
    Key? key,
    required this.businessName,
    required this.businessEmail,
    required this.initials,
    this.avatarColor = const Color(0xFF1E40AF),
  }) : super(key: key);

  @override
  Widget build(BuildContext context) {
    final sizes = ResponsiveSizes(context);

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          'HOW IT WILL APPEAR ON RECEIPTS',
          style: TextStyle(
            fontSize: sizes.fontXSmall,
            fontWeight: FontWeight.w600,
            color: AppColors.darkGray,
            letterSpacing: 0.5,
          ),
        ),
        SizedBox(height: sizes.paddingMedium),
        Container(
          width: double.infinity,
          padding: EdgeInsets.all(sizes.paddingMedium),
          decoration: BoxDecoration(
            color: Color(0xFFF3F4F6),
            borderRadius: BorderRadius.circular(12),
          ),
          child: Container(
            padding: EdgeInsets.all(sizes.paddingMedium),
            decoration: BoxDecoration(
              color: Colors.white,
              borderRadius: BorderRadius.circular(12),
            ),
            child: Row(
              children: [
                // Avatar
                Container(
                  width: sizes.scale(60, tabletSize: 70),
                  height: sizes.scale(60, tabletSize: 70),
                  decoration: BoxDecoration(
                    gradient: LinearGradient(
                      colors: [avatarColor, Color(0xFF059669)],
                      begin: Alignment.topLeft,
                      end: Alignment.bottomRight,
                    ),
                    borderRadius: BorderRadius.circular(12),
                  ),
                  child: Center(
                    child: Text(
                      initials.isEmpty ? 'SA' : initials,
                      style: TextStyle(
                        fontSize: sizes.scale(20, tabletSize: 24),
                        fontWeight: FontWeight.bold,
                        color: Colors.white,
                      ),
                    ),
                  ),
                ),
                SizedBox(width: sizes.paddingMedium),
                // Business Info
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        businessName.isEmpty ? 'Studio Aurora' : businessName,
                        style: TextStyle(
                          fontSize: sizes.fontMedium,
                          fontWeight: FontWeight.bold,
                          color: AppColors.darkText,
                        ),
                      ),
                      SizedBox(height: 4),
                      Text(
                        businessEmail.isEmpty
                            ? 'hello@studioaurora.design'
                            : businessEmail,
                        style: TextStyle(
                          fontSize: sizes.fontSmall,
                          color: AppColors.darkGray,
                          fontWeight: FontWeight.w500,
                        ),
                      ),
                    ],
                  ),
                ),
                SizedBox(width: sizes.paddingMedium),
                // Receipt Number
                Column(
                  crossAxisAlignment: CrossAxisAlignment.end,
                  children: [
                    Text(
                      'RECEIPT',
                      style: TextStyle(
                        fontSize: sizes.fontXSmall,
                        color: AppColors.darkGray,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                    SizedBox(height: 4),
                    Text(
                      'RP-2042',
                      style: TextStyle(
                        fontSize: sizes.fontMedium,
                        fontWeight: FontWeight.bold,
                        color: AppColors.primaryBlue,
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ),
        ),
        SizedBox(height: sizes.paddingXLarge),
      ],
    );
  }
}