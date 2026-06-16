import 'package:flutter/material.dart';
import 'package:paytrack/core/constants/app_color.dart';
import 'package:paytrack/core/constants/app_strings.dart';
import 'package:paytrack/core/constants/app_text.dart';
import 'package:paytrack/core/responsive/app_responsive.dart';
import 'package:paytrack/features/business_setup/presentation/widgets/currecny_dropdown/currency_dropdown.dart';
import 'package:paytrack/features/receipt_screen/data/models/receipt_item.dart';
import 'package:paytrack/features/receipt_screen/presentation/page/receipt_preview_screen.dart';
import 'package:paytrack/shared/app_widgets/app_button.dart';
import 'package:paytrack/shared/app_widgets/app_toast.dart';
import 'package:paytrack/shared/app_widgets/app_top_bar.dart';
import 'package:paytrack/shared/app_widgets/textfield.dart';

class CreateReceiptScreen extends StatefulWidget {
  const CreateReceiptScreen({super.key});

  @override
  State<CreateReceiptScreen> createState() => _CreateReceiptScreenState();
}

class _LineItemForm {
  _LineItemForm({
    required this.description,
    required this.qty,
    required this.unitPrice,
  });

  final TextEditingController description;
  final TextEditingController qty;
  final TextEditingController unitPrice;

  double get lineTotal {
    final quantity = int.tryParse(qty.text) ?? 0;
    final price = double.tryParse(unitPrice.text) ?? 0;
    return quantity * price;
  }

  void dispose() {
    description.dispose();
    qty.dispose();
    unitPrice.dispose();
  }
}

class _CreateReceiptScreenState extends State<CreateReceiptScreen> {
  final _clientNameController = TextEditingController(text: 'Studio Mango');
  final _clientEmailController = TextEditingController(
    text: 'billing@studiomango.com',
  );
  final _dateController = TextEditingController(text: '06/13/2026');

  String _currencyCode = 'USD';
  bool _taxEnabled = true;
  static const double _taxRate = 0.08;

  final List<_LineItemForm> _items = [
    _LineItemForm(
      description: TextEditingController(text: 'Brand identity system'),
      qty: TextEditingController(text: '1'),
      unitPrice: TextEditingController(text: '1800'),
    ),
    _LineItemForm(
      description: TextEditingController(text: 'Logo concept revisions'),
      qty: TextEditingController(text: '2'),
      unitPrice: TextEditingController(text: '220'),
    ),
  ];

  static const Map<String, String> _currencySymbols = {
    'USD': '\$',
    'EUR': '€',
    'GBP': '£',
    'PKR': 'Rs ',
    'CAD': 'C\$',
    'AUD': 'A\$',
    'INR': '₹',
    'JPY': '¥',
    'SGD': 'S\$',
    'AED': 'AED ',
  };

  TextStyle _itemInputStyle(ResponsiveSizes sizes) {
    return TextStyle(
      color: AppColors.darkText,
      fontSize: sizes.fontRegular,
      fontWeight: FontWeight.w500,
    );
  }

  InputDecoration _itemFieldDecoration(
    ResponsiveSizes sizes, {
    String? hintText,
    String? prefixText,
  }) {
    return InputDecoration(
      hintText: hintText,
      hintStyle: TextStyle(
        color: AppColors.darkGray,
        fontSize: sizes.fontRegular,
      ),
      prefixText: prefixText,
      prefixStyle: _itemInputStyle(sizes),
      filled: true,
      fillColor: AppColors.lightGray,
      border: OutlineInputBorder(
        borderRadius: BorderRadius.circular(8),
        borderSide: const BorderSide(color: AppColors.mediumGray),
      ),
      enabledBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(8),
        borderSide: const BorderSide(color: AppColors.mediumGray),
      ),
      focusedBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(8),
        borderSide: const BorderSide(color: AppColors.primaryBlue),
      ),
      contentPadding: EdgeInsets.all(sizes.paddingMedium),
    );
  }

  @override
  void dispose() {
    _clientNameController.dispose();
    _clientEmailController.dispose();
    _dateController.dispose();
    for (final item in _items) {
      item.dispose();
    }
    super.dispose();
  }

  double get _subtotal => _items.fold(0, (sum, item) => sum + item.lineTotal);

  double get _tax => _taxEnabled ? _subtotal * _taxRate : 0;

  double get _total => _subtotal + _tax;

  String _formatMoney(double value) {
    final symbol = _currencySymbols[_currencyCode] ?? '\$';
    final fixed = value.toStringAsFixed(2);
    final parts = fixed.split('.');
    final intPart = parts[0];
    final buffer = StringBuffer();
    for (var i = 0; i < intPart.length; i++) {
      if (i > 0 && (intPart.length - i) % 3 == 0) {
        buffer.write(',');
      }
      buffer.write(intPart[i]);
    }
    return '$symbol${buffer.toString()}.${parts[1]}';
  }

  ReceiptItem _buildReceipt() {
    final initials = _clientNameController.text
        .split(' ')
        .where((w) => w.isNotEmpty)
        .map((w) => w[0])
        .take(2)
        .join()
        .toUpperCase();

    return ReceiptItem(
      id: 'RP-${DateTime.now().millisecondsSinceEpoch % 10000}',
      clientName: _clientNameController.text,
      clientEmail: _clientEmailController.text,
      initials: initials.isEmpty ? 'NA' : initials,
      date: DateTime(2026, 6, 13),
      currencyCode: _currencyCode,
      formattedAmount: _formatMoney(_total),
      status: ReceiptStatus.paid,
      avatarColor: AppColors.getCurrencyColor(_currencyCode),
      businessName: 'Studio Aurora',
      businessEmail: 'hello@studioaurora.design',
      lineItems: _items
          .where((i) => i.description.text.trim().isNotEmpty)
          .map(
            (i) => ReceiptLineItem(
              name: i.description.text,
              quantity: int.tryParse(i.qty.text) ?? 0,
              amount: _formatMoney(i.lineTotal),
            ),
          )
          .toList(),
      subtotal: _formatMoney(_subtotal),
      tax: _formatMoney(_tax),
      total: _formatMoney(_total),
    );
  }

  void _addItem() {
    setState(() {
      _items.add(
        _LineItemForm(
          description: TextEditingController(),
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
    final sizes = ResponsiveSizes(context);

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
                  _sectionCard(
                    sizes,
                    child: Column(
                      children: [
                        AppTextField(
                          label: AppStrings.clientNameLabel,
                          hintText: 'Studio Mango',
                          controller: _clientNameController,
                          fillColor: AppColors.white,
                          onChanged: (_) => setState(() {}),
                        ),
                        SizedBox(height: sizes.paddingMedium),
                        AppTextField(
                          label: AppStrings.clientEmailLabel,
                          hintText: 'billing@studiomango.com',
                          controller: _clientEmailController,
                          keyboardType: TextInputType.emailAddress,
                          fillColor: AppColors.white,
                        ),
                        SizedBox(height: sizes.paddingMedium),
                        AppTextField(
                          label: AppStrings.receiptDateLabel,
                          hintText: '06/13/2026',
                          controller: _dateController,
                          fillColor: AppColors.white,
                        ),
                        SizedBox(height: sizes.paddingMedium),
                        CurrencyPreferenceDropdown(
                          selectedCurrency: _currencyCode,
                          label: AppStrings.currencyLabel,
                          onChanged: (value) {
                            setState(() => _currencyCode = value);
                          },
                        ),
                      ],
                    ),
                  ),
                  SizedBox(height: sizes.paddingLarge),
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      AppText(
                        AppStrings.itemsLabel,
                        fontSize: sizes.fontMedium,
                        fontWeight: FontWeight.w700,
                        color: AppColors.darkText,
                      ),
                      AppText(
                        '${_items.length} items',
                        fontSize: sizes.fontSmall,
                        color: AppColors.darkGray,
                      ),
                    ],
                  ),
                  SizedBox(height: sizes.paddingMedium),
                  ...List.generate(_items.length, (index) {
                    return Padding(
                      padding: EdgeInsets.only(bottom: sizes.paddingMedium),
                      child: _itemCard(sizes, index),
                    );
                  }),
                  _addItemButton(sizes),
                  SizedBox(height: sizes.paddingMedium),
                  _summaryCard(sizes),
                ],
              ),
            ),
          ),
          Container(
            padding: EdgeInsets.fromLTRB(
              sizes.paddingMedium,
              sizes.paddingMedium,
              sizes.paddingMedium,
              sizes.paddingLarge,
            ),
            decoration: const BoxDecoration(
              color: AppColors.white,
              border: Border(top: BorderSide(color: AppColors.mediumGray)),
            ),
            child: Row(
              children: [
                Expanded(
                  child: AppButton(
                    text: AppStrings.previewReceipt,
                    type: ButtonType.outline,
                    customBackgroundColor: AppColors.white,
                    customTextColor: AppColors.primaryBlue,
                    onPressed: () {
                      Navigator.of(context).push(
                        MaterialPageRoute(
                          builder: (_) =>
                              ReceiptPreviewScreen(receipt: _buildReceipt()),
                        ),
                      );
                    },
                  ),
                ),
                SizedBox(width: sizes.paddingMedium),
                Expanded(
                  child: AppButton(
                    text: AppStrings.saveReceipt,
                    type: ButtonType.success,
                    onPressed: () {
                      AppToast.success(
                        context,
                        message: AppStrings.receiptSaved,
                      );
                      Navigator.of(context).pop();
                    },
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _sectionCard(ResponsiveSizes sizes, {required Widget child}) {
    return Container(
      width: double.infinity,
      padding: EdgeInsets.all(sizes.paddingMedium),
      decoration: BoxDecoration(
        color: AppColors.white,
        borderRadius: BorderRadius.circular(sizes.cardBorderRadius),
        border: Border.all(color: AppColors.mediumGray),
        boxShadow: const [
          BoxShadow(
            color: AppColors.shadow,
            blurRadius: 8,
            offset: Offset(0, 2),
          ),
        ],
      ),
      child: child,
    );
  }

  Widget _itemCard(ResponsiveSizes sizes, int index) {
    final item = _items[index];

    return _sectionCard(
      sizes,
      child: Column(
        children: [
          Row(
            children: [
              Expanded(
                child: TextField(
                  controller: item.description,
                  style: _itemInputStyle(sizes),
                  onChanged: (_) => setState(() {}),
                  decoration: _itemFieldDecoration(
                    sizes,
                    hintText: AppStrings.itemDescriptionHint,
                  ),
                ),
              ),
              SizedBox(width: sizes.paddingSmall),
              Material(
                color: AppColors.error.withOpacity(0.12),
                borderRadius: BorderRadius.circular(10),
                child: InkWell(
                  onTap: () => _removeItem(index),
                  borderRadius: BorderRadius.circular(10),
                  child: SizedBox(
                    width: 40,
                    height: 40,
                    child: Icon(
                      Icons.close_rounded,
                      color: AppColors.error,
                      size: sizes.fontMedium,
                    ),
                  ),
                ),
              ),
            ],
          ),
          SizedBox(height: sizes.paddingMedium),
          Row(
            children: [
              SizedBox(
                width: 72,
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    AppText(
                      AppStrings.qtyLabelShort,
                      fontSize: sizes.fontXSmall,
                      fontWeight: FontWeight.w600,
                      color: AppColors.darkText,
                    ),
                    SizedBox(height: sizes.paddingXSmall),
                    TextField(
                      controller: item.qty,
                      style: _itemInputStyle(sizes),
                      keyboardType: TextInputType.number,
                      onChanged: (_) => setState(() {}),
                      decoration: _itemFieldDecoration(sizes).copyWith(
                        contentPadding: EdgeInsets.all(sizes.paddingSmall),
                      ),
                    ),
                  ],
                ),
              ),
              SizedBox(width: sizes.paddingMedium),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    AppText(
                      AppStrings.unitPriceLabel,
                      fontSize: sizes.fontXSmall,
                      fontWeight: FontWeight.w600,
                      color: AppColors.darkText,
                    ),
                    SizedBox(height: sizes.paddingXSmall),
                    TextField(
                      controller: item.unitPrice,
                      style: _itemInputStyle(sizes),
                      keyboardType: const TextInputType.numberWithOptions(
                        decimal: true,
                      ),
                      onChanged: (_) => setState(() {}),
                      decoration: _itemFieldDecoration(
                        sizes,
                        prefixText: '${_currencySymbols[_currencyCode] ?? '\$'} ',
                      ).copyWith(
                        contentPadding: EdgeInsets.all(sizes.paddingSmall),
                      ),
                    ),
                  ],
                ),
              ),
              SizedBox(width: sizes.paddingMedium),
              Column(
                crossAxisAlignment: CrossAxisAlignment.end,
                children: [
                  AppText(
                    AppStrings.amountLabel,
                    fontSize: sizes.fontXSmall,
                    fontWeight: FontWeight.w600,
                    color: AppColors.darkText,
                  ),
                  SizedBox(height: sizes.paddingSmall),
                  AppText(
                    _formatMoney(item.lineTotal),
                    fontSize: sizes.fontRegular,
                    fontWeight: FontWeight.w700,
                    color: AppColors.darkText,
                  ),
                ],
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _addItemButton(ResponsiveSizes sizes) {
    return Material(
      color: Colors.transparent,
      child: InkWell(
        onTap: _addItem,
        borderRadius: BorderRadius.circular(sizes.cardBorderRadius),
        child: Container(
          width: double.infinity,
          padding: EdgeInsets.symmetric(vertical: sizes.paddingMedium),
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(sizes.cardBorderRadius),
            border: Border.all(
              color: AppColors.primaryBlue.withOpacity(0.4),
              width: 1.5,
              strokeAlign: BorderSide.strokeAlignInside,
            ),
          ),
          child: Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Icon(
                Icons.add_rounded,
                color: AppColors.primaryBlue,
                size: sizes.fontLarge,
              ),
              SizedBox(width: sizes.paddingSmall),
              AppText(
                AppStrings.addItem,
                fontSize: sizes.fontRegular,
                fontWeight: FontWeight.w600,
                color: AppColors.primaryBlue,
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _summaryCard(ResponsiveSizes sizes) {
    return _sectionCard(
      sizes,
      child: Column(
        children: [
          _summaryRow(sizes, AppStrings.subtotalLabel, _formatMoney(_subtotal)),
          SizedBox(height: sizes.paddingSmall),
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Row(
                children: [
                  Switch(
                    value: _taxEnabled,
                    activeThumbColor: AppColors.white,
                    activeTrackColor: AppColors.emeraldGreen,
                    onChanged: (value) {
                      setState(() => _taxEnabled = value);
                    },
                  ),
                  AppText(
                    AppStrings.taxLabel,
                    fontSize: sizes.fontRegular,
                    color: AppColors.darkGray,
                  ),
                ],
              ),
              AppText(
                _formatMoney(_tax),
                fontSize: sizes.fontRegular,
                fontWeight: FontWeight.w600,
                color: AppColors.darkText,
              ),
            ],
          ),
          SizedBox(height: sizes.paddingMedium),
          const Divider(color: AppColors.mediumGray, height: 1),
          SizedBox(height: sizes.paddingMedium),
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              AppText(
                AppStrings.totalLabel,
                fontSize: sizes.fontLarge,
                fontWeight: FontWeight.w700,
                color: AppColors.darkText,
              ),
              AppText(
                _formatMoney(_total),
                fontSize: sizes.fontXLarge,
                fontWeight: FontWeight.w800,
                color: AppColors.primaryBlue,
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _summaryRow(ResponsiveSizes sizes, String label, String value) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        AppText(label, fontSize: sizes.fontRegular, color: AppColors.darkGray),
        AppText(
          value,
          fontSize: sizes.fontRegular,
          fontWeight: FontWeight.w600,
          color: AppColors.darkText,
        ),
      ],
    );
  }
}
