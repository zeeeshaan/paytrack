import 'package:flutter/material.dart';
import '../../../../../shared/app_widgets/textfield.dart';

class BusinessPhoneField extends StatelessWidget {
  final TextEditingController controller;
  final String? error;
  final Function(String)? onChanged;

  const BusinessPhoneField({
    Key? key,
    required this.controller,
    this.error,
    this.onChanged,
  }) : super(key: key);

  @override
  Widget build(BuildContext context) {
    return AppTextField(
      label: 'Business Phone',
      hintText: 'Enter your business phone',
      controller: controller,
      keyboardType: TextInputType.number,
      inputFormatters: kDigitsOnlyInputFormatters,
      onChanged: onChanged,
      errorText: error,
      showErrorBorder: error != null,
      isRequired: true,
    );
  }
}