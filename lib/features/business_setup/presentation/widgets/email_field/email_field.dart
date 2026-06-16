import 'package:flutter/material.dart';
import '../../../../../shared/app_widgets/textfield.dart';

class BusinessEmailField extends StatelessWidget {
  final TextEditingController controller;
  final String? error;
  final Function(String)? onChanged;

  const BusinessEmailField({
    Key? key,
    required this.controller,
    this.error,
    this.onChanged,
  }) : super(key: key);

  @override
  Widget build(BuildContext context) {
    return AppTextField(
      label: 'Business Email',
      hintText: 'Enter your business email',
      controller: controller,
      keyboardType: TextInputType.emailAddress,
      onChanged: onChanged,
      errorText: error,
      showErrorBorder: error != null,
      isRequired: true,
    );
  }
}