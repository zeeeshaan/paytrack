import 'package:flutter/material.dart';
import 'package:paytrack/core/constants/app_color.dart';
import 'package:paytrack/core/responsive/app_responsive.dart';
import 'package:paytrack/shared/app_widgets/app_button.dart';
import 'package:paytrack/shared/app_widgets/textfield.dart';

/// Reusable bottom sheet for editing a single settings field.
class SettingsEditFieldSheet extends StatefulWidget {
  const SettingsEditFieldSheet({
    super.key,
    required this.title,
    required this.label,
    required this.initialValue,
    this.keyboardType = TextInputType.text,
    this.maxLines = 1,
  });

  final String title;
  final String label;
  final String initialValue;
  final TextInputType keyboardType;
  final int maxLines;

  static Future<String?> show({
    required BuildContext context,
    required String title,
    required String label,
    required String initialValue,
    TextInputType keyboardType = TextInputType.text,
    int maxLines = 1,
  }) {
    return showModalBottomSheet<String>(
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
        child: SettingsEditFieldSheet(
          title: title,
          label: label,
          initialValue: initialValue,
          keyboardType: keyboardType,
          maxLines: maxLines,
        ),
      ),
    );
  }

  @override
  State<SettingsEditFieldSheet> createState() => _SettingsEditFieldSheetState();
}

class _SettingsEditFieldSheetState extends State<SettingsEditFieldSheet> {
  late final TextEditingController _controller;

  @override
  void initState() {
    super.initState();
    _controller = TextEditingController(text: widget.initialValue);
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  void _save() {
    Navigator.of(context).pop(_controller.text.trim());
  }

  @override
  Widget build(BuildContext context) {
    final sizes = ResponsiveSizes(context);

    return SafeArea(
      child: Padding(
        padding: EdgeInsets.fromLTRB(
          sizes.paddingLarge,
          sizes.paddingLarge,
          sizes.paddingLarge,
          sizes.paddingMedium,
        ),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Text(
              widget.title,
              style: TextStyle(
                fontSize: sizes.fontLarge,
                fontWeight: FontWeight.w700,
                color: AppColors.darkText,
              ),
            ),
            SizedBox(height: sizes.paddingLarge),
            AppTextField(
              label: widget.label,
              hintText: widget.label,
              controller: _controller,
              keyboardType: widget.keyboardType,
              maxLines: widget.maxLines,
              minLines: widget.maxLines,
            ),
            SizedBox(height: sizes.paddingLarge),
            AppButton(
              text: 'Save',
              width: double.infinity,
              onPressed: _save,
            ),
          ],
        ),
      ),
    );
  }
}
