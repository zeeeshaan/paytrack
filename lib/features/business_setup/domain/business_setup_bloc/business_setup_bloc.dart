import 'dart:io';

import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:paytrack/core/business/business_settings_store.dart';
import 'package:paytrack/core/constants/app_assets.dart';
import 'package:paytrack/core/constants/app_strings.dart';
import 'package:paytrack/core/error/error_handler.dart';
import 'package:paytrack/core/helper/image_picker.dart';
import 'package:paytrack/features/business_setup/data/models/business_setup_request.dart';
import 'package:paytrack/features/business_setup/data/repo/business_repository.dart';
import 'package:paytrack/features/business_setup/domain/business_setup_bloc/business_setup_event.dart';
import 'package:paytrack/features/business_setup/domain/business_setup_bloc/business_setup_state.dart';

/// Business logic for business setup screen.
/// Flow: UI event -> validate -> repository -> emit state -> UI navigates.
class BusinessSetupBloc
    extends Bloc<BusinessSetupEvent, BusinessSetupState> {
  BusinessSetupBloc({BusinessRepository? businessRepository})
      : _businessRepository = businessRepository ?? BusinessRepository(),
        super(const BusinessSetupState()) {
    on<BusinessSetupSubmitted>(_onSubmitted);
  }

  final BusinessRepository _businessRepository;

  Future<void> _onSubmitted(
    BusinessSetupSubmitted event,
    Emitter<BusinessSetupState> emit,
  ) async {
    final validationState = _validate(event);
    if (validationState != null) {
      emit(validationState);
      return;
    }

    emit(
      state.copyWith(
        status: BusinessSetupStatus.loading,
        clearFieldErrors: true,
        clearFailureMessage: true,
        clearBusinessProfile: true,
      ),
    );

    try {
      final request = BusinessSetupRequest(
        name: event.name,
        email: event.email,
        phone: event.phone,
        address: event.address,
        currency: event.currency,
        logoFile: event.logoFile,
      );

      final businessProfile =
          await _businessRepository.saveBusinessProfile(request);

      BusinessSettingsStore.instance.apply(businessProfile);

      emit(
        state.copyWith(
          status: BusinessSetupStatus.success,
          businessProfile: businessProfile,
          clearFailureMessage: true,
          clearFieldErrors: true,
        ),
      );
    } catch (error) {
      final failure = ErrorHandler.handle(error);
      emit(
        state.copyWith(
          status: BusinessSetupStatus.failure,
          failureMessage: failure.message,
          clearBusinessProfile: true,
        ),
      );
    }
  }

  BusinessSetupState? _validate(BusinessSetupSubmitted event) {
    final nameError = _validateName(event.name);
    final emailError = _validateEmail(event.email);
    final phoneError = _validatePhone(event.phone);
    final addressError = _validateAddress(event.address);
    final logoError = _validateLogo(event.logoFile);

    final hasError = nameError != null ||
        emailError != null ||
        phoneError != null ||
        addressError != null ||
        logoError != null;

    if (!hasError) return null;

    return BusinessSetupState(
      status: BusinessSetupStatus.validationError,
      nameError: nameError,
      emailError: emailError,
      phoneError: phoneError,
      addressError: addressError,
      logoError: logoError,
    );
  }

  String? _validateName(String value) {
    final trimmed = value.trim();
    if (trimmed.isEmpty) return 'Business name is required';
    if (trimmed.length < 2) {
      return 'Business name must be at least 2 characters';
    }
    return null;
  }

  String? _validateEmail(String value) {
    final trimmed = value.trim();
    if (trimmed.isEmpty) return 'Business email is required';
    if (!RegExp(AppConstants.emailRegex).hasMatch(trimmed)) {
      return AppStrings.emailInvalid;
    }
    return null;
  }

  String? _validatePhone(String value) {
    final digitsOnly = value.replaceAll(RegExp(r'\D'), '');
    if (digitsOnly.isEmpty) return 'Business phone is required';
    if (digitsOnly.length < 10) {
      return 'Phone number must be at least 10 digits';
    }
    return null;
  }

  String? _validateAddress(String value) {
    final trimmed = value.trim();
    if (trimmed.isEmpty) return 'Business address is required';
    if (trimmed.length < 5) {
      return 'Please enter a valid address';
    }
    return null;
  }

  String? _validateLogo(File? logoFile) {
    if (logoFile == null) return null;

    if (!ImagePickerHelper.isValidImageFile(logoFile)) {
      return 'Please select a valid image (PNG, JPG)';
    }

    if (!ImagePickerHelper.isValidFileSize(logoFile)) {
      return 'Image size must be less than 5MB';
    }

    return null;
  }
}
