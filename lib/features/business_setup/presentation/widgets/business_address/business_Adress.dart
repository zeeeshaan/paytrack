import 'package:flutter/material.dart';

import '../../../../../core/responsive/app_responsive.dart';
import '../../../../../shared/app_widgets/textfield.dart';
class BusinessAddressField extends StatelessWidget {
  final TextEditingController controller;
  final String? error;
  final Function(String)? onChanged;

  const BusinessAddressField({
    Key? key,
    required this.controller,
    this.error,
    this.onChanged,
  }) : super(key: key);

  @override
  Widget build(BuildContext context) {
    final sizes = ResponsiveSizes(context);

    return AppTextField(
      label: 'Business Address',
      hintText: 'Enter your business address',
      controller: controller,
      keyboardType: TextInputType.multiline,
      onChanged: onChanged,
      errorText: error,
      showErrorBorder: error != null,
      maxLines: 3,
      minLines: 3,
      isRequired: true,
    );
  }
}