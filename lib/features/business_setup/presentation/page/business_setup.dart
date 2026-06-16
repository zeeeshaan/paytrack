import 'dart:io';
import 'package:flutter/material.dart';
import 'package:paytrack/core/constants/app_color.dart';
import 'package:paytrack/core/constants/app_strings.dart';
import 'package:paytrack/core/helper/image_picker.dart';
import 'package:paytrack/core/responsive/app_responsive.dart';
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

class BusinessSetupScreen extends StatefulWidget {
  const BusinessSetupScreen({super.key});

  @override
  State<BusinessSetupScreen> createState() => _BusinessSetupScreenState();
}

class _BusinessSetupScreenState extends State<BusinessSetupScreen> {
  // Controllers
  final businessNameController = TextEditingController();
  final businessEmailController = TextEditingController();
  final businessPhoneController = TextEditingController();
  final businessAddressController = TextEditingController();

  // State variables
  String selectedCurrency = 'USD';
  File? selectedLogo;
  bool isLoading = false;

  // Error variables (for future validation)
  String? businessNameError;
  String? businessEmailError;
  String? businessPhoneError;
  String? businessAddressError;

  @override
  void initState() {
    super.initState();
    businessNameController.addListener(() => setState(() {}));
    businessEmailController.addListener(() => setState(() {}));
  }

  @override
  void dispose() {
    businessNameController.dispose();
    businessEmailController.dispose();
    businessPhoneController.dispose();
    businessAddressController.dispose();
    super.dispose();
  }

  Future<void> _handleLogoUpload() async {
    try {
      // Show dialog to choose between camera and gallery
      final File? pickedFile = await showDialog<File?>(
        context: context,
        builder: (BuildContext context) {
          return AlertDialog(
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(16),
            ),
            backgroundColor: Colors.white,
            title: const Text(
              'Select Logo',
              style: TextStyle(
                fontWeight: FontWeight.bold,
                color: Color(0xFF111827),
              ),
            ),
            content: const Text(
              'Choose where to pick your business logo from',
              style: TextStyle(
                color: Color(0xFF6B7280),
              ),
            ),
            actions: [
              TextButton(
                onPressed: () => Navigator.of(context).pop(),
                child: const Text(
                  'Cancel',
                  style: TextStyle(color: Color(0xFF6B7280)),
                ),
              ),
              TextButton(
                onPressed: () async {
                  Navigator.of(context).pop();
                  final file = await ImagePickerHelper.pickImageFromCamera();
                  if (mounted) {
                    _updateLogo(file);
                  }
                },
                child: const Text(
                  'Camera',
                  style: TextStyle(color: Color(0xFF1E40AF)),
                ),
              ),
              TextButton(
                onPressed: () async {
                  Navigator.of(context).pop();
                  final file = await ImagePickerHelper.pickImageFromGallery();
                  if (mounted) {
                    _updateLogo(file);
                  }
                },
                child: const Text(
                  'Gallery',
                  style: TextStyle(color: Color(0xFF1E40AF)),
                ),
              ),
            ],
          );
        },
      );
    } catch (e) {
      if (mounted) {
        await AppToast.error(
          context,
          message: 'Failed to pick image',
        );
      }
    }
  }

  void _updateLogo(File? file) {
    if (file == null) return;

    // Validate image
    if (!ImagePickerHelper.isValidImageFile(file)) {
      AppToast.error(
        context,
        message: 'Please select a valid image (PNG, JPG)',
      );
      return;
    }

    // Validate file size
    if (!ImagePickerHelper.isValidFileSize(file)) {
      AppToast.error(
        context,
        message: 'Image size must be less than 5MB',
      );
      return;
    }

    setState(() {
      selectedLogo = file;
    });

    AppToast.success(
      context,
      message: 'Logo uploaded successfully',
    );
  }

  Future<void> _handleSaveAndContinue() async {
    // Validate required fields
    if (businessNameController.text.isEmpty) {
      await AppToast.error(
        context,
        message: 'Please enter business name',
      );
      return;
    }

    if (businessEmailController.text.isEmpty) {
      await AppToast.error(
        context,
        message: 'Please enter business email',
      );
      return;
    }

    if (businessPhoneController.text.isEmpty) {
      await AppToast.error(
        context,
        message: 'Please enter business phone',
      );
      return;
    }

    if (businessAddressController.text.isEmpty) {
      await AppToast.error(
        context,
        message: 'Please enter business address',
      );
      return;
    }

    setState(() => isLoading = true);

    try {
      // TODO: Implement actual save logic here
      // Example: Save to backend/local storage
      await Future.delayed(Duration(seconds: 2));

      if (mounted) {
        await AppToast.success(
          context,
          message: 'Business setup saved successfully!',
        );
        // TODO: Navigate to next screen
        // Navigator.of(context).pushNamed('/home');
      }
    } catch (e) {
      if (mounted) {
        await AppToast.error(
          context,
          message: 'Failed to save business setup',
        );
      }
    } finally {
      if (mounted) {
        setState(() => isLoading = false);
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final sizes = ResponsiveSizes(context);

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
              // Header
              BusinessSetupHeader(),

              // Preview Card
              BusinessPreviewCard(
                businessName: businessNameController.text,
                businessEmail: businessEmailController.text,
                initials: _getInitials(businessNameController.text),
              ),

              // Business Name Field
              BusinessNameField(
                controller: businessNameController,
                error: businessNameError,
                onChanged: (value) {
                  setState(() {});
                },
              ),
              SizedBox(height: sizes.paddingMedium),

              // Business Logo Upload
              BusinessLogoUpload(
                selectedImage: selectedLogo,
                onImageSelected: _updateLogo,
              ),
              SizedBox(height: sizes.paddingMedium),

              // Business Email Field
              BusinessEmailField(
                controller: businessEmailController,
                error: businessEmailError,
                onChanged: (value) {
                  setState(() {});
                },
              ),
              SizedBox(height: sizes.paddingMedium),

              // Business Phone Field
              BusinessPhoneField(
                controller: businessPhoneController,
                error: businessPhoneError,
                onChanged: (value) {},
              ),
              SizedBox(height: sizes.paddingMedium),

              // Business Address Field
              BusinessAddressField(
                controller: businessAddressController,
                error: businessAddressError,
                onChanged: (value) {},
              ),
              SizedBox(height: sizes.paddingMedium),

              // Currency Preference Dropdown
              CurrencyPreferenceDropdown(
                selectedCurrency: selectedCurrency,
                onChanged: (currency) {
                  setState(() {
                    selectedCurrency = currency;
                  });
                },
              ),

              // Save & Continue Button
              BusinessSaveContinueButton(
                onPressed: _handleSaveAndContinue,
                isLoading: isLoading,
                isEnabled: !isLoading,
              ),

              SizedBox(height: sizes.paddingXLarge),
            ],
          ),
        ),
    );
  }

  String _getInitials(String name) {
    if (name.isEmpty) return 'SA';
    final parts = name.split(' ');
    if (parts.length >= 2) {
      return '${parts[0][0]}${parts[1][0]}'.toUpperCase();
    }
    return name.substring(0, 1).toUpperCase();
  }
}