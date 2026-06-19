import 'package:flutter/material.dart';
import 'package:paytrack/core/constants/app_color.dart';
import 'package:paytrack/core/receipt_mode/receipt_mode.dart';
import 'package:paytrack/core/receipt_mode/receipt_mode_store.dart';
import 'package:paytrack/features/receipt_screen/presentation/page/forms/agency_receipt_form.dart';
import 'package:paytrack/features/receipt_screen/presentation/page/forms/developer_receipt_form.dart';
import 'package:paytrack/features/receipt_screen/presentation/page/forms/retail_receipt_form.dart';
import 'package:paytrack/features/receipt_screen/presentation/widgets/receipt_mode_picker/receipt_mode_picker_dialog.dart';

/// Routes to the correct receipt form based on saved business type.
class CreateReceiptScreen extends StatefulWidget {
  const CreateReceiptScreen({super.key, this.onReceiptSaved});

  final VoidCallback? onReceiptSaved;

  @override
  State<CreateReceiptScreen> createState() => _CreateReceiptScreenState();
}

class _CreateReceiptScreenState extends State<CreateReceiptScreen> {
  ReceiptMode? _mode;
  bool _loading = true;

  @override
  void initState() {
    super.initState();
    _initMode();
  }

  Future<void> _initMode() async {
    await ReceiptModeStore.instance.ensureLoaded();
    var mode = ReceiptModeStore.instance.mode;

    if (!mounted) return;

    if (mode == null) {
      final picked = await ReceiptModePickerDialog.show(
        context,
        barrierDismissible: false,
      );
      if (!mounted) return;
      if (picked == null) {
        Navigator.of(context).pop();
        return;
      }
      try {
        await ReceiptModeStore.instance.save(picked);
      } catch (_) {
        ReceiptModeStore.instance.apply(picked);
      }
      mode = picked;
    }

    setState(() {
      _mode = mode;
      _loading = false;
    });
  }

  @override
  Widget build(BuildContext context) {
    if (_loading) {
      return const Scaffold(
        backgroundColor: AppColors.lightGray,
        body: Center(child: CircularProgressIndicator()),
      );
    }

    return switch (_mode!) {
      ReceiptMode.developer =>
        DeveloperReceiptForm(onReceiptSaved: widget.onReceiptSaved),
      ReceiptMode.agency =>
        AgencyReceiptForm(onReceiptSaved: widget.onReceiptSaved),
      ReceiptMode.retail =>
        RetailReceiptForm(onReceiptSaved: widget.onReceiptSaved),
    };
  }
}
