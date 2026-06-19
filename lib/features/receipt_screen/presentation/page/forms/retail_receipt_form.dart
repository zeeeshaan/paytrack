import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:paytrack/core/constants/app_color.dart';
import 'package:paytrack/core/constants/app_strings.dart';
import 'package:paytrack/core/constants/app_text.dart';
import 'package:paytrack/core/helper/money_formatter.dart';
import 'package:paytrack/core/responsive/app_responsive.dart';
import 'package:paytrack/features/receipt_screen/data/models/receipt_item.dart';
import 'package:paytrack/features/receipt_screen/domain/create_receipt_bloc/create_receipt_bloc.dart';
import 'package:paytrack/features/receipt_screen/domain/create_receipt_bloc/create_receipt_event.dart';
import 'package:paytrack/features/receipt_screen/domain/create_receipt_bloc/create_receipt_state.dart';
import 'package:paytrack/features/receipt_screen/presentation/page/forms/create_receipt_bottom_bar.dart';
import 'package:paytrack/features/receipt_screen/presentation/page/forms/create_receipt_form_helper.dart';
import 'package:paytrack/shared/app_widgets/app_toast.dart';
import 'package:paytrack/shared/app_widgets/app_top_bar.dart';
import 'package:paytrack/shared/app_widgets/textfield.dart';

class _RetailLineItem {
  _RetailLineItem({
    required this.name,
    required this.qty,
    required this.unitPrice,
  });

  final TextEditingController name;
  final TextEditingController qty;
  final TextEditingController unitPrice;

  double get lineTotal {
    final q = int.tryParse(qty.text) ?? 0;
    final p = double.tryParse(unitPrice.text) ?? 0;
    return q * p;
  }

  void dispose() {
    name.dispose();
    qty.dispose();
    unitPrice.dispose();
  }
}

/// Retail / shop receipt with products, quantity and unit price.
class RetailReceiptForm extends StatefulWidget {
  const RetailReceiptForm({super.key, this.onReceiptSaved});

  final VoidCallback? onReceiptSaved;

  @override
  State<RetailReceiptForm> createState() => _RetailReceiptFormState();
}

class _RetailReceiptFormState extends State<RetailReceiptForm> {
  final _clientName = TextEditingController();
  final _amountPaid = TextEditingController(text: '0');
  late final TextEditingController _date;

  final List<_RetailLineItem> _items = [
    _RetailLineItem(
      name: TextEditingController(),
      qty: TextEditingController(text: '1'),
      unitPrice: TextEditingController(),
    ),
  ];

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
    _amountPaid.dispose();
    _date.dispose();
    for (final i in _items) {
      i.dispose();
    }
    super.dispose();
  }

  double get _subtotal => _items.fold(0, (s, i) => s + i.lineTotal);
  double get _total => _subtotal;
  double get _paid =>
      (double.tryParse(_amountPaid.text) ?? 0).clamp(0, _total);
  double get _remaining => (_total - _paid).clamp(0, double.infinity);

  List<ReceiptLineItem> _lineItems(String currency) {
    return _items
        .where((i) => i.name.text.trim().isNotEmpty && i.lineTotal > 0)
        .map((i) {
          final q = int.tryParse(i.qty.text) ?? 1;
          final unit = double.tryParse(i.unitPrice.text) ?? 0;
          final total = i.lineTotal;
          return ReceiptLineItem(
            name: i.name.text.trim(),
            quantity: q,
            unitPrice: unit,
            amount: CreateReceiptFormHelper.formatMoney(total, currency),
            amountValue: total,
          );
        })
        .toList();
  }

  void _save(BuildContext context, CreateReceiptState state) {
    final business = state.business;
    if (business == null) return;

    final lineItems = _lineItems(business.currency);
    if (lineItems.isEmpty) {
      AppToast.error(context, message: 'Please add at least one product.');
      return;
    }

    context.read<CreateReceiptBloc>().add(
          CreateReceiptSubmitted(
            CreateReceiptFormHelper.buildRequest(
              business: business,
              clientName: _clientName.text.trim().isEmpty
                  ? 'Walk-in Customer'
                  : _clientName.text.trim(),
              clientEmail: '',
              receiptDate: CreateReceiptFormHelper.parseReceiptDate(_date.text),
              lineItems: lineItems,
              subtotal: _subtotal,
              tax: 0,
              totalAmount: _total,
              amountPaid: _paid,
            ),
          ),
        );
  }

  void _addItem() {
    setState(() {
      _items.add(
        _RetailLineItem(
          name: TextEditingController(),
          qty: TextEditingController(text: '1'),
          unitPrice: TextEditingController(),
        ),
      );
    });
  }

  void _removeItem(int index) {
    if (_items.length <= 1) return;
    setState(() {
      _items[index].dispose();
      _items.removeAt(index);
    });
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
                          hintText: 'Walk-in Customer',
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
                        SizedBox(height: sizes.paddingLarge),
                        AppText(
                          AppStrings.itemsLabel,
                          fontSize: sizes.fontMedium,
                          fontWeight: FontWeight.w700,
                        ),
                        SizedBox(height: sizes.paddingMedium),
                        ...List.generate(_items.length, (index) {
                          return Padding(
                            padding: EdgeInsets.only(
                              bottom: sizes.paddingMedium,
                            ),
                            child: _productCard(sizes, index, currency),
                          );
                        }),
                        _addProductButton(sizes),
                        SizedBox(height: sizes.paddingMedium),
                        _summaryCard(sizes, currency),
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
                              clientName: _clientName.text.isEmpty
                                  ? 'Walk-in Customer'
                                  : _clientName.text,
                              clientEmail: '',
                              date: CreateReceiptFormHelper.parseReceiptDate(
                                _date.text,
                              ),
                              lineItems: _lineItems(currency),
                              subtotal: _subtotal,
                              tax: 0,
                              total: _total,
                              amountPaid: _paid,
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

  Widget _productCard(ResponsiveSizes sizes, int index, String currency) {
    final item = _items[index];
    final symbol = MoneyFormatter.currencySymbols[currency] ?? currency;

    return Container(
      padding: EdgeInsets.all(sizes.paddingMedium),
      decoration: BoxDecoration(
        color: AppColors.white,
        borderRadius: BorderRadius.circular(sizes.cardBorderRadius),
        border: Border.all(color: AppColors.mediumGray),
      ),
      child: Column(
        children: [
          Row(
            children: [
              Expanded(
                child: AppTextField(
                  label: AppStrings.productLabel,
                  hintText: AppStrings.productHint,
                  controller: item.name,
                  fillColor: AppColors.lightGray,
                  onChanged: (_) => setState(() {}),
                ),
              ),
              IconButton(
                onPressed: () => _removeItem(index),
                icon: const Icon(Icons.close_rounded, color: AppColors.error),
              ),
            ],
          ),
          SizedBox(height: sizes.paddingSmall),
          Row(
            children: [
              Expanded(
                child: AppTextField(
                  label: AppStrings.qtyLabelShort,
                  hintText: '1',
                  controller: item.qty,
                  keyboardType: TextInputType.number,
                  fillColor: AppColors.lightGray,
                  onChanged: (_) => setState(() {}),
                ),
              ),
              SizedBox(width: sizes.paddingMedium),
              Expanded(
                flex: 2,
                child: AppTextField(
                  label: AppStrings.unitPriceLabel,
                  hintText: '0.00',
                  controller: item.unitPrice,
                  keyboardType: const TextInputType.numberWithOptions(
                    decimal: true,
                  ),
                  fillColor: AppColors.lightGray,
                  onChanged: (_) => setState(() {}),
                ),
              ),
              SizedBox(width: sizes.paddingMedium),
              Column(
                crossAxisAlignment: CrossAxisAlignment.end,
                children: [
                  AppText(
                    AppStrings.amountLabel,
                    fontSize: sizes.fontXSmall,
                    color: AppColors.darkGray,
                  ),
                  AppText(
                    '$symbol${item.lineTotal.toStringAsFixed(2)}',
                    fontWeight: FontWeight.w700,
                  ),
                ],
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _addProductButton(ResponsiveSizes sizes) {
    return OutlinedButton.icon(
      onPressed: _addItem,
      icon: const Icon(Icons.add_rounded),
      label: Text(AppStrings.addItem),
    );
  }

  Widget _summaryCard(ResponsiveSizes sizes, String currency) {
    return Container(
      padding: EdgeInsets.all(sizes.paddingMedium),
      decoration: BoxDecoration(
        color: AppColors.white,
        borderRadius: BorderRadius.circular(sizes.cardBorderRadius),
        border: Border.all(color: AppColors.mediumGray),
      ),
      child: Column(
        children: [
          _row(
            sizes,
            AppStrings.subtotalLabel,
            CreateReceiptFormHelper.formatMoney(_subtotal, currency),
          ),
          _row(
            sizes,
            AppStrings.totalLabel,
            CreateReceiptFormHelper.formatMoney(_total, currency),
            bold: true,
          ),
          SizedBox(height: sizes.paddingSmall),
          AppTextField(
            label: AppStrings.amountPaidLabel,
            hintText: '0',
            controller: _amountPaid,
            keyboardType: const TextInputType.numberWithOptions(decimal: true),
            fillColor: AppColors.lightGray,
            onChanged: (_) => setState(() {}),
          ),
          if (_remaining > 0)
            _row(
              sizes,
              AppStrings.paymentLeftLabel,
              CreateReceiptFormHelper.formatMoney(_remaining, currency),
            ),
        ],
      ),
    );
  }

  Widget _row(
    ResponsiveSizes sizes,
    String label,
    String value, {
    bool bold = false,
  }) {
    return Padding(
      padding: EdgeInsets.symmetric(vertical: sizes.paddingXSmall),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          AppText(label, color: AppColors.darkGray),
          AppText(
            value,
            fontWeight: bold ? FontWeight.w800 : FontWeight.w600,
          ),
        ],
      ),
    );
  }
}
