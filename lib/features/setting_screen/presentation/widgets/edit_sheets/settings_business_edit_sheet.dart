import 'package:flutter/material.dart';
import 'package:paytrack/core/constants/app_color.dart';
import 'package:paytrack/core/constants/app_strings.dart';
import 'package:paytrack/core/constants/app_text.dart';
import 'package:paytrack/core/responsive/app_responsive.dart';
import 'package:paytrack/features/business_setup/data/models/business_profile.dart';
import 'package:paytrack/features/business_setup/presentation/widgets/business_address/business_Adress.dart';
import 'package:paytrack/features/business_setup/presentation/widgets/currecny_dropdown/currency_dropdown.dart';
import 'package:paytrack/features/business_setup/presentation/widgets/email_field/email_field.dart';
import 'package:paytrack/features/business_setup/presentation/widgets/name_field/field.dart';
import 'package:paytrack/features/business_setup/presentation/widgets/phone_field/phone_field.dart';
import 'package:paytrack/shared/app_widgets/app_button.dart';

class SettingsBusinessEditResult {
  const SettingsBusinessEditResult({
    required this.name,
    required this.email,
    required this.phone,
    required this.address,
    required this.currency,
  });

  final String name;
  final String email;
  final String phone;
  final String address;
  final String currency;
}

/// Bottom sheet to edit all business fields at once.
class SettingsBusinessEditSheet extends StatefulWidget {
  const SettingsBusinessEditSheet({
    super.key,
    required this.business,
  });

  final BusinessProfile business;

  static Future<SettingsBusinessEditResult?> show({
    required BuildContext context,
    required BusinessProfile business,
  }) {
    return showModalBottomSheet<SettingsBusinessEditResult>(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.white,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
      ),
      builder: (_) => Padding(
        padding: EdgeInsets.only(
          bottom: MediaQuery.of(context).viewInsets.bottom,
        ),
        child: SettingsBusinessEditSheet(business: business),
      ),
    );
  }

  @override
  State<SettingsBusinessEditSheet> createState() =>
      _SettingsBusinessEditSheetState();
}

class _SettingsBusinessEditSheetState extends State<SettingsBusinessEditSheet> {
  late final TextEditingController _nameController;
  late final TextEditingController _emailController;
  late final TextEditingController _phoneController;
  late final TextEditingController _addressController;
  late String _selectedCurrency;

  @override
  void initState() {
    super.initState();
    _nameController = TextEditingController(text: widget.business.name);
    _emailController = TextEditingController(text: widget.business.email);
    _phoneController = TextEditingController(text: widget.business.phone);
    _addressController = TextEditingController(text: widget.business.address);
    _selectedCurrency = widget.business.currency;
  }

  @override
  void dispose() {
    _nameController.dispose();
    _emailController.dispose();
    _phoneController.dispose();
    _addressController.dispose();
    super.dispose();
  }

  void _save() {
    Navigator.of(context).pop(
      SettingsBusinessEditResult(
        name: _nameController.text,
        email: _emailController.text,
        phone: _phoneController.text,
        address: _addressController.text,
        currency: _selectedCurrency,
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final sizes = ResponsiveSizes(context);

    return SafeArea(
      child: SingleChildScrollView(
        padding: EdgeInsets.fromLTRB(
          sizes.paddingLarge,
          sizes.paddingLarge,
          sizes.paddingLarge,
          sizes.paddingMedium,
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Text(
              'Edit Business Info',
              style: TextStyle(
                fontSize: sizes.fontLarge,
                fontWeight: FontWeight.w700,
                color: AppColors.darkText,
              ),
            ),
            SizedBox(height: sizes.paddingLarge),
            BusinessNameField(controller: _nameController),
            SizedBox(height: sizes.paddingMedium),
            BusinessEmailField(controller: _emailController),
            SizedBox(height: sizes.paddingMedium),
            BusinessPhoneField(controller: _phoneController),
            SizedBox(height: sizes.paddingMedium),
            BusinessAddressField(controller: _addressController),
            SizedBox(height: sizes.paddingMedium),
            CurrencyPreferenceDropdown(
              selectedCurrency: _selectedCurrency,
              onChanged: (currency) {
                setState(() => _selectedCurrency = currency);
              },
            ),
            if (_selectedCurrency != widget.business.currency) ...[
              SizedBox(height: sizes.paddingSmall),
              AppText(
                AppStrings.currencyConversionHint,
                fontSize: sizes.fontXSmall,
                color: AppColors.darkGray,
              ),
            ],
            SizedBox(height: sizes.paddingLarge),
            AppButton(
              text: 'Save Changes',
              width: double.infinity,
              onPressed: _save,
            ),
          ],
        ),
      ),
    );
  }
}
