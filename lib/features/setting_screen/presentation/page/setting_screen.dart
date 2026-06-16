import 'package:flutter/material.dart';
import 'package:paytrack/core/constants/app_strings.dart';
import 'package:paytrack/core/receipt_template/receipt_template_store.dart';
import 'package:paytrack/core/responsive/app_responsive.dart';
import 'package:paytrack/shared/app_widgets/app_button.dart';
import 'package:paytrack/shared/app_widgets/app_top_bar.dart';

import '../../../../shared/app_widgets/app_toast.dart';
import '../page/receipt_design_screen.dart';
import '../widgets/logo_picker/logo_picker.dart';
import '../widgets/profile_summary_card/profile_summary_card.dart';
import '../widgets/section_header/header.dart';
import '../widgets/section_list/list_tile.dart';

class SettingScreen extends StatefulWidget {
  const SettingScreen({super.key});

  @override
  State<SettingScreen> createState() => _SettingScreenState();
}

class _SettingScreenState extends State<SettingScreen> {
  String? _businessLogoPath;

  @override
  Widget build(BuildContext context) {
    final sizes = ResponsiveSizes(context);
    final currentTemplate = ReceiptTemplateStore.instance.current;

    return AppPage(
      appBar: AppTopBar(
        title: AppStrings.navSettings,
        useHeadingStyle: true,
      ),
      body: SingleChildScrollView(
          padding: EdgeInsets.fromLTRB(
            sizes.paddingMedium,
            sizes.paddingSmall,
            sizes.paddingMedium,
            sizes.paddingXLarge,
          ),
          child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const SettingsProfileSummaryCard(
              name: 'Alex Rivera',
              email: 'alex@studioaurora.design',
              initials: 'AR',
              receiptsCount: '48',
              clientsCount: '23',
              revenueAmount: '\$14.2k',
              businessName: 'Studio Aurora',
            ),
            SizedBox(height: sizes.paddingLarge),
            const SettingSectionHeader(title: 'Receipt'),
            SettingGroup(
              children: [
                SettingListTile(
                  title: AppStrings.receiptDesignMenuTitle,
                  value: currentTemplate.name,
                  leadingIcon: Icons.palette_outlined,
                  onTap: () async {
                    await Navigator.of(context).push(
                      MaterialPageRoute(
                        builder: (_) => const ReceiptDesignScreen(),
                      ),
                    );
                    setState(() {});
                  },
                ),
              ],
            ),
            SizedBox(height: sizes.paddingLarge),
            const SettingSectionHeader(title: 'Account'),
            SettingGroup(
              children: [
                SettingListTile(
                  title: 'Profile Name',
                  value: 'Alex Rivera',
                  leadingIcon: Icons.person_outline_rounded,
                  onTap: () {},
                ),
                SettingListTile(
                  title: 'Email',
                  value: 'alex@studioaurora.design',
                  leadingIcon: Icons.email_outlined,
                  onTap: () {},
                ),
                SettingListTile(
                  title: 'Phone',
                  value: '+1 (415) 555-0142',
                  leadingIcon: Icons.phone_outlined,
                  onTap: () {},
                ),
              ],
            ),
            SizedBox(height: sizes.paddingLarge),
            const SettingSectionHeader(title: 'Business Info'),
            SettingGroup(
              children: [
                SettingListTile(
                  title: 'Business Name',
                  value: 'Studio Aurora',
                  leadingIcon: Icons.business_outlined,
                  onTap: () {},
                ),
              ],
            ),
            SizedBox(height: sizes.paddingMedium),
            BusinessLogoPicker(
              currentImagePath: _businessLogoPath,
              onImageSelected: (path) {
                setState(() => _businessLogoPath = path);
              },
            ),
            SizedBox(height: sizes.paddingXLarge),
            AppButton(
              text: 'Log out',
              type: ButtonType.danger,
              width: double.infinity,
              onPressed: () {
                AppToast.success(context, message: 'Logged out successfully!');
              },
            ),
          ],
        ),
      ),
    );
  }
}
