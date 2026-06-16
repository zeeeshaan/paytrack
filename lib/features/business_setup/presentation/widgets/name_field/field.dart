import 'package:flutter/material.dart';
import '../../../../../shared/app_widgets/textfield.dart';

class BusinessNameField extends StatelessWidget {
  final TextEditingController controller;
  final String? error;
  final Function(String)? onChanged;

  const BusinessNameField({
    super.key,
    required this.controller,
    this.error,
    this.onChanged,
  });

  @override
  Widget build(BuildContext context) {
    return AppTextField(
      label: 'Business Name',
      hintText: 'Enter your business name',
      controller: controller,
      keyboardType: TextInputType.text,
      onChanged: onChanged,
      errorText: error,
      showErrorBorder: error != null,
      isRequired: true,
    );
  }
}