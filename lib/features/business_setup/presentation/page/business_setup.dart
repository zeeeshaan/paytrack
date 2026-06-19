import 'dart:io';

import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:paytrack/core/constants/app_color.dart';
import 'package:paytrack/core/constants/app_strings.dart';
import 'package:paytrack/core/responsive/app_responsive.dart';
import 'package:paytrack/features/business_setup/domain/business_setup_bloc/business_setup_bloc.dart';
import 'package:paytrack/features/business_setup/domain/business_setup_bloc/business_setup_event.dart';
import 'package:paytrack/features/business_setup/domain/business_setup_bloc/business_setup_state.dart';
import 'package:paytrack/features/home_screen/presentation/page/home_shell_screen.dart';
import 'package:paytrack/shared/app_widgets/app_toast.dart';
import 'package:paytrack/shared/app_widgets/app_top_bar.dart';

import '../widgets/business_address/business_Adress.dart';
import '../widgets/business_logo/logo.dart';
import '../widgets/currecny_dropdown/currency_dropdown.dart';
import '../widgets/email_field/email_field.dart';
import '../widgets/header/header.dart';
import '../widgets/name_field/field.dart';
import '../widgets/phone_field/phone_field.dart';
import '../widgets/preview_card/card.dart';
import '../widgets/save_buton/button.dart';

/// Business setup screen — UI only.
/// Business logic lives in [BusinessSetupBloc].
class BusinessSetupScreen extends StatelessWidget {
  const BusinessSetupScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return BlocProvider(
      create: (_) => BusinessSetupBloc(),
      child: const _BusinessSetupView(),
    );
  }
}

class _BusinessSetupView extends StatefulWidget {
  const _BusinessSetupView();

  @override
  State<_BusinessSetupView> createState() => _BusinessSetupViewState();
}

class _BusinessSetupViewState extends State<_BusinessSetupView> {
  final businessNameController = TextEditingController();
  final businessEmailController = TextEditingController();
  final businessPhoneController = TextEditingController();
  final businessAddressController = TextEditingController();

  String selectedCurrency = 'PKR';
  File? selectedLogo;

  @override
  void initState() {
    super.initState();
    businessNameController.addListener(_refreshPreview);
    businessEmailController.addListener(_refreshPreview);
  }

  @override
  void dispose() {
    businessNameController
      ..removeListener(_refreshPreview)
      ..dispose();
    businessEmailController
      ..removeListener(_refreshPreview)
      ..dispose();
    businessPhoneController.dispose();
    businessAddressController.dispose();
    super.dispose();
  }

  void _refreshPreview() {
    setState(() {});
  }

  void _onSavePressed() {
    context.read<BusinessSetupBloc>().add(
          BusinessSetupSubmitted(
            name: businessNameController.text,
            email: businessEmailController.text,
            phone: businessPhoneController.text,
            address: businessAddressController.text,
            currency: selectedCurrency,
            logoFile: selectedLogo,
          ),
        );
  }

  void _onLogoSelected(File? file) {
    setState(() => selectedLogo = file);
  }

  String _getInitials(String name) {
    final trimmed = name.trim();
    if (trimmed.isEmpty) return 'SA';

    final parts =
        trimmed.split(RegExp(r'\s+')).where((part) => part.isNotEmpty).toList();

    if (parts.length >= 2) {
      return '${parts[0][0]}${parts[1][0]}'.toUpperCase();
    }

    return parts.first[0].toUpperCase();
  }

  @override
  Widget build(BuildContext context) {
    final sizes = ResponsiveSizes(context);

    return BlocListener<BusinessSetupBloc, BusinessSetupState>(
      listenWhen: (previous, current) => previous.status != current.status,
      listener: (context, state) async {
        if (state.status == BusinessSetupStatus.success) {
          AppToast.success(
            context,
            message: 'Business setup saved successfully!',
          );

          Navigator.of(context).pushAndRemoveUntil(
            MaterialPageRoute(builder: (context) => const HomeShellScreen()),
            (_) => false,
          );
          return;
        }

        if (state.status == BusinessSetupStatus.failure) {
          AppToast.error(
            context,
            message: state.failureMessage ??
                'Failed to save business setup. Please try again.',
          );
          return;
        }

        if (state.status == BusinessSetupStatus.validationError) {
          AppToast.error(
            context,
            message: 'Please fix errors before continuing',
          );
        }
      },
      child: BlocBuilder<BusinessSetupBloc, BusinessSetupState>(
        builder: (context, state) {
          return AppPage(
            backgroundColor: AppColors.lightGray,
            appBar: AppTopBar(
              title: AppStrings.businessSetupTitle,
              showBackButton: true,
              centerTitle: true,
            ),
            body: SingleChildScrollView(
              padding: EdgeInsets.fromLTRB(
                sizes.isPhone ? sizes.paddingMedium : sizes.paddingXLarge,
                0,
                sizes.isPhone ? sizes.paddingMedium : sizes.paddingXLarge,
                sizes.paddingXLarge,
              ),
              child: Column(
                children: [
                  const BusinessSetupHeader(),
                  BusinessPreviewCard(
                    businessName: businessNameController.text,
                    businessEmail: businessEmailController.text,
                    initials: _getInitials(businessNameController.text),
                  ),
                  BusinessNameField(
                    controller: businessNameController,
                    error: state.nameError,
                    onChanged: (_) {},
                  ),
                  SizedBox(height: sizes.paddingMedium),
                  BusinessLogoUpload(
                    selectedImage: selectedLogo,
                    onImageSelected: _onLogoSelected,
                  ),
                  if (state.logoError != null)
                    Padding(
                      padding: EdgeInsets.only(top: sizes.paddingSmall),
                      child: Align(
                        alignment: Alignment.centerLeft,
                        child: Text(
                          state.logoError!,
                          style: TextStyle(
                            fontSize: sizes.fontXSmall,
                            color: const Color(0xFFDC2626),
                            fontWeight: FontWeight.w500,
                          ),
                        ),
                      ),
                    ),
                  SizedBox(height: sizes.paddingMedium),
                  BusinessEmailField(
                    controller: businessEmailController,
                    error: state.emailError,
                    onChanged: (_) {},
                  ),
                  SizedBox(height: sizes.paddingMedium),
                  BusinessPhoneField(
                    controller: businessPhoneController,
                    error: state.phoneError,
                    onChanged: (_) {},
                  ),
                  SizedBox(height: sizes.paddingMedium),
                  BusinessAddressField(
                    controller: businessAddressController,
                    error: state.addressError,
                    onChanged: (_) {},
                  ),
                  SizedBox(height: sizes.paddingMedium),
                  CurrencyPreferenceDropdown(
                    selectedCurrency: selectedCurrency,
                    onChanged: (currency) {
                      setState(() => selectedCurrency = currency);
                    },
                  ),
                  BusinessSaveContinueButton(
                    onPressed: _onSavePressed,
                    isLoading: state.isLoading,
                    isEnabled: !state.isLoading,
                  ),
                  SizedBox(height: sizes.paddingXLarge),
                ],
              ),
            ),
          );
        },
      ),
    );
  }
}
