import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:paytrack/core/constants/app_color.dart';
import 'package:paytrack/core/constants/app_strings.dart';
import 'package:paytrack/core/constants/app_text.dart';
import 'package:paytrack/core/responsive/app_responsive.dart';
import 'package:paytrack/features/receipt_screen/data/models/receipt_item.dart';
import 'package:paytrack/features/receipt_screen/domain/create_receipt_bloc/create_receipt_bloc.dart';
import 'package:paytrack/features/receipt_screen/domain/create_receipt_bloc/create_receipt_event.dart';
import 'package:paytrack/features/receipt_screen/domain/create_receipt_bloc/create_receipt_state.dart';
import 'package:paytrack/features/receipt_screen/presentation/page/forms/create_receipt_form_helper.dart';
import 'package:paytrack/features/receipt_screen/presentation/page/forms/create_receipt_bottom_bar.dart';
import 'package:paytrack/shared/app_widgets/app_toast.dart';
import 'package:paytrack/shared/app_widgets/app_top_bar.dart';
import 'package:paytrack/shared/app_widgets/textfield.dart';

/// Simple freelancer/developer receipt: client, purpose, total, paid, remaining.
class DeveloperReceiptForm extends StatefulWidget {
  const DeveloperReceiptForm({super.key, this.onReceiptSaved});

  final VoidCallback? onReceiptSaved;

  @override
  State<DeveloperReceiptForm> createState() => _DeveloperReceiptFormState();
}

class _DeveloperReceiptFormState extends State<DeveloperReceiptForm> {
  final _clientName = TextEditingController();
  final _purpose = TextEditingController();
  final _total = TextEditingController();
  final _amountPaid = TextEditingController(text: '0');
  late final TextEditingController _date;

  @override
  void initState() {
    super.initState();
    _date = TextEditingController(
      text: CreateReceiptFormHelper.formatDate(DateTime.now()),
    );
  }

  @override
  void dispose() {
    _clientName.dispose();
    _purpose.dispose();
    _total.dispose();
    _amountPaid.dispose();
    _date.dispose();
    super.dispose();
  }

  double get _totalAmount => double.tryParse(_total.text) ?? 0;
  double get _paid =>
      (double.tryParse(_amountPaid.text) ?? 0).clamp(0, _totalAmount);
  double get _remaining => (_totalAmount - _paid).clamp(0, double.infinity);

  void _save(BuildContext context, CreateReceiptState state) {
    final business = state.business;
    if (business == null) return;

    if (_clientName.text.trim().isEmpty) {
      AppToast.error(context, message: 'Please enter client name.');
      return;
    }
    if (_purpose.text.trim().isEmpty) {
      AppToast.error(context, message: 'Please enter purpose / service.');
      return;
    }
    if (_totalAmount <= 0) {
      AppToast.error(context, message: 'Please enter total amount.');
      return;
    }

    final currency = business.currency;
    final purpose = _purpose.text.trim();
    final lineItems = [
      ReceiptLineItem(
        name: purpose,
        amount: CreateReceiptFormHelper.formatMoney(_totalAmount, currency),
        amountValue: _totalAmount,
      ),
    ];

    context.read<CreateReceiptBloc>().add(
          CreateReceiptSubmitted(
            CreateReceiptFormHelper.buildRequest(
              business: business,
              clientName: _clientName.text.trim(),
              clientEmail: '',
              receiptDate: CreateReceiptFormHelper.parseReceiptDate(_date.text),
              lineItems: lineItems,
              subtotal: _totalAmount,
              tax: 0,
              totalAmount: _totalAmount,
              amountPaid: _paid,
              notes: purpose,
            ),
          ),
        );
  }

  @override
  Widget build(BuildContext context) {
    return BlocProvider(
      create: (_) => CreateReceiptBloc()..add(const CreateReceiptStarted()),
      child: BlocConsumer<CreateReceiptBloc, CreateReceiptState>(
        listener: (context, state) {
          if (state.status == CreateReceiptStatus.success) {
            AppToast.success(context, message: AppStrings.receiptSaved);
            Navigator.of(context).pop(true);
          } else if (state.status == CreateReceiptStatus.failure &&
              state.failureMessage != null) {
            AppToast.error(context, message: state.failureMessage!);
          }
        },
        builder: (context, state) {
          final sizes = ResponsiveSizes(context);
          final isSaving = state.status == CreateReceiptStatus.saving;
          final business = state.business;
          final currency = business?.currency ?? 'USD';

          if (state.status == CreateReceiptStatus.loadingBusiness) {
            return const Scaffold(
              body: Center(child: CircularProgressIndicator()),
            );
          }

          return AppPage(
            backgroundColor: AppColors.lightGray,
            appBar: AppTopBar(
              title: AppStrings.createReceiptTitle,
              showBackButton: true,
              centerTitle: true,
            ),
            body: Column(
              children: [
                Expanded(
                  child: SingleChildScrollView(
                    padding: EdgeInsets.all(sizes.paddingMedium),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        if (business != null) ...[
                          CreateReceiptFormHelper.businessBanner(
                            sizes,
                            business,
                          ),
                          SizedBox(height: sizes.paddingMedium),
                        ],
                        AppTextField(
                          label: AppStrings.clientNameLabel,
                          hintText: 'Client name',
                          controller: _clientName,
                          fillColor: AppColors.white,
                        ),
                        SizedBox(height: sizes.paddingMedium),
                        AppTextField(
                          label: AppStrings.receiptDateLabel,
                          hintText: 'MM/DD/YYYY',
                          controller: _date,
                          fillColor: AppColors.white,
                        ),
                        SizedBox(height: sizes.paddingMedium),
                        AppTextField(
                          label: AppStrings.purposeLabel,
                          hintText: AppStrings.purposeHint,
                          controller: _purpose,
                          fillColor: AppColors.white,
                          maxLines: 3,
                        ),
                        SizedBox(height: sizes.paddingMedium),
                        AppTextField(
                          label: AppStrings.totalAmountLabel,
                          hintText: '0.00',
                          controller: _total,
                          keyboardType: const TextInputType.numberWithOptions(
                            decimal: true,
                          ),
                          fillColor: AppColors.white,
                          onChanged: (_) => setState(() {}),
                        ),
                        SizedBox(height: sizes.paddingMedium),
                        AppTextField(
                          label: AppStrings.amountPaidLabel,
                          hintText: '0',
                          controller: _amountPaid,
                          keyboardType: const TextInputType.numberWithOptions(
                            decimal: true,
                          ),
                          fillColor: AppColors.white,
                          onChanged: (_) => setState(() {}),
                        ),
                        if (_remaining > 0) ...[
                          SizedBox(height: sizes.paddingSmall),
                          Row(
                            mainAxisAlignment: MainAxisAlignment.spaceBetween,
                            children: [
                              AppText(
                                AppStrings.paymentLeftLabel,
                                color: AppColors.darkGray,
                              ),
                              AppText(
                                CreateReceiptFormHelper.formatMoney(
                                  _remaining,
                                  currency,
                                ),
                                fontWeight: FontWeight.w700,
                                color: AppColors.warning,
                              ),
                            ],
                          ),
                        ],
                      ],
                    ),
                  ),
                ),
                createReceiptBottomBar(
                  sizes,
                  isSaving: isSaving,
                  canSave: business != null,
                  onPreview: business == null
                      ? null
                      : () {
                          CreateReceiptFormHelper.openPreview(
                            context,
                            CreateReceiptFormHelper.buildPreview(
                                  blocState: state,
                                  clientName: _clientName.text,
                                  clientEmail: '',
                                  date: CreateReceiptFormHelper.parseReceiptDate(
                                    _date.text,
                                  ),
                                  lineItems: [
                                    ReceiptLineItem(
                                      name: _purpose.text.isEmpty
                                          ? 'Service'
                                          : _purpose.text,
                                      amount: CreateReceiptFormHelper.formatMoney(
                                        _totalAmount,
                                        currency,
                                      ),
                                      amountValue: _totalAmount,
                                    ),
                                  ],
                                  subtotal: _totalAmount,
                                  tax: 0,
                                  total: _totalAmount,
                                  amountPaid: _paid,
                                  notes: _purpose.text,
                                ),
                            onReceiptSaved: widget.onReceiptSaved,
                          );
                        },
                  onSave: () => _save(context, state),
                ),
              ],
            ),
          );
        },
      ),
    );
  }
}
