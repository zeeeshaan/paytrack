import 'package:flutter/material.dart';
import 'package:paytrack/core/constants/app_color.dart';
import 'package:paytrack/core/constants/app_strings.dart';
import 'package:paytrack/core/responsive/app_responsive.dart';

class CurrencyModel {
  final String code;
  final String name;
  final String flag;

  CurrencyModel({
    required this.code,
    required this.name,
    required this.flag,
  });
}

class CurrencyPreferenceDropdown extends StatelessWidget {
  final String selectedCurrency;
  final String label;
  final Function(String)? onChanged;

  const CurrencyPreferenceDropdown({
    super.key,
    required this.selectedCurrency,
    this.label = AppStrings.currencyPreferenceLabel,
    this.onChanged,
  });

  static final List<CurrencyModel> currencies = [
    CurrencyModel(code: 'USD', name: 'United States Dollar', flag: '🇺🇸'),
    CurrencyModel(code: 'EUR', name: 'Euro', flag: '🇪🇺'),
    CurrencyModel(code: 'GBP', name: 'British Pound', flag: '🇬🇧'),
    CurrencyModel(code: 'PKR', name: 'Pakistani Rupee', flag: '🇵🇰'),
    CurrencyModel(code: 'CAD', name: 'Canadian Dollar', flag: '🇨🇦'),
    CurrencyModel(code: 'AUD', name: 'Australian Dollar', flag: '🇦🇺'),
    CurrencyModel(code: 'INR', name: 'Indian Rupee', flag: '🇮🇳'),
    CurrencyModel(code: 'JPY', name: 'Japanese Yen', flag: '🇯🇵'),
    CurrencyModel(code: 'SGD', name: 'Singapore Dollar', flag: '🇸🇬'),
    CurrencyModel(code: 'AED', name: 'UAE Dirham', flag: '🇦🇪'),
  ];

  @override
  Widget build(BuildContext context) {
    final sizes = ResponsiveSizes(context);
    final menuWidth =
        MediaQuery.sizeOf(context).width - (sizes.paddingMedium * 4);

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          label,
          style: TextStyle(
            fontSize: sizes.fontSmall,
            fontWeight: FontWeight.w600,
            color: AppColors.darkText,
          ),
        ),
        SizedBox(height: sizes.paddingSmall),
        Theme(
          data: Theme.of(context).copyWith(
            canvasColor: Colors.white,
          ),
          child: Container(
            decoration: BoxDecoration(
              border: Border.all(
                color: const Color(0xFFD1D5DB),
                width: 1.5,
              ),
              borderRadius: BorderRadius.circular(12),
              color: Colors.white,
            ),
            child: DropdownButtonHideUnderline(
              child: DropdownButton<String>(
                value: selectedCurrency,
                isExpanded: true,
                iconEnabledColor: AppColors.primaryBlue,
                icon: Icon(
                  Icons.expand_more,
                  size: sizes.fontLarge,
                  color: AppColors.primaryBlue,
                ),
                padding: EdgeInsets.symmetric(
                  horizontal: sizes.paddingMedium,
                  vertical: sizes.paddingSmall,
                ),
                style: TextStyle(
                  fontSize: sizes.fontRegular,
                  fontWeight: FontWeight.w600,
                  color: AppColors.darkText,
                ),
                dropdownColor: Colors.white,
                borderRadius: BorderRadius.circular(12),
                menuMaxHeight: 320,
                selectedItemBuilder: (context) {
                  return currencies.map((currency) {
                    return Align(
                      alignment: Alignment.centerLeft,
                      child: Text(
                        '${currency.flag}  ${currency.code}',
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: TextStyle(
                          fontSize: sizes.fontRegular,
                          fontWeight: FontWeight.w600,
                          color: AppColors.darkText,
                        ),
                      ),
                    );
                  }).toList();
                },
                items: currencies.map((currency) {
                  return DropdownMenuItem<String>(
                    value: currency.code,
                    child: SizedBox(
                      width: menuWidth,
                      child: Row(
                        children: [
                          Text(
                            currency.flag,
                            style: TextStyle(fontSize: sizes.fontLarge),
                          ),
                          SizedBox(width: sizes.paddingSmall),
                          Expanded(
                            child: Text(
                              '${currency.code} — ${currency.name}',
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                              style: TextStyle(
                                fontSize: sizes.fontRegular,
                                fontWeight: FontWeight.w500,
                                color: AppColors.darkText,
                              ),
                            ),
                          ),
                        ],
                      ),
                    ),
                  );
                }).toList(),
                onChanged: (value) {
                  if (value != null) {
                    onChanged?.call(value);
                  }
                },
              ),
            ),
          ),
        ),
      ],
    );
  }
}
