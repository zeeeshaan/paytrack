import 'dart:io';

import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:paytrack/core/business/business_settings_store.dart';
import 'package:paytrack/core/constants/app_assets.dart';
import 'package:paytrack/core/constants/app_strings.dart';
import 'package:paytrack/core/error/error_handler.dart';
import 'package:paytrack/core/helper/image_picker.dart';
import 'package:paytrack/core/receipt_template/receipt_template_store.dart';
import 'package:paytrack/features/setting_screen/data/models/update_business_request.dart';
import 'package:paytrack/features/setting_screen/data/models/update_profile_request.dart';
import 'package:paytrack/features/setting_screen/data/repo/settings_repository.dart';
import 'package:paytrack/features/setting_screen/domain/settings_bloc/settings_event.dart';
import 'package:paytrack/features/setting_screen/domain/settings_bloc/settings_state.dart';

/// Business logic for settings screen.
class SettingsBloc extends Bloc<SettingsEvent, SettingsState> {
  SettingsBloc({SettingsRepository? settingsRepository})
      : _settingsRepository = settingsRepository ?? SettingsRepository(),
        super(const SettingsState()) {
    on<SettingsStarted>(_onStarted);
    on<SettingsRefresh>(_onRefresh);
    on<SettingsReceiptDesignUpdated>(_onReceiptDesignUpdated);
    on<SettingsProfileUpdateSubmitted>(_onProfileUpdateSubmitted);
    on<SettingsBusinessUpdateSubmitted>(_onBusinessUpdateSubmitted);
    on<SettingsBusinessLogoUpdateSubmitted>(_onBusinessLogoUpdateSubmitted);
    on<SettingsLogoutSubmitted>(_onLogoutSubmitted);
  }

  final SettingsRepository _settingsRepository;

  Future<void> _onStarted(
    SettingsStarted event,
    Emitter<SettingsState> emit,
  ) async {
    final hasCachedData = state.data != null;
    if (!hasCachedData) {
      emit(
        state.copyWith(
          status: SettingsStatus.loading,
          clearFailureMessage: true,
          clearFieldErrors: true,
        ),
      );
    }

    try {
      final data = await _settingsRepository.loadSettings();
      if (data.business != null) {
        BusinessSettingsStore.instance.apply(data.business!);
      }
      emit(
        state.copyWith(
          status: SettingsStatus.loaded,
          data: data,
          clearFailureMessage: true,
          clearFieldErrors: true,
        ),
      );
    } catch (error) {
      if (hasCachedData) return;

      final failure = ErrorHandler.handle(error);
      emit(
        state.copyWith(
          status: SettingsStatus.failure,
          failureMessage: failure.message,
        ),
      );
    }
  }

  Future<void> _onRefresh(
    SettingsRefresh event,
    Emitter<SettingsState> emit,
  ) async {
    final current = state.data;
    if (current == null) {
      add(const SettingsStarted());
      return;
    }

    try {
      final data = await _settingsRepository.refreshStats(current);
      emit(
        state.copyWith(
          status: SettingsStatus.loaded,
          data: data,
        ),
      );
    } catch (_) {}
  }

  void _onReceiptDesignUpdated(
    SettingsReceiptDesignUpdated event,
    Emitter<SettingsState> emit,
  ) {
    final current = state.data;
    if (current == null) return;

    emit(
      state.copyWith(
        data: current.copyWith(
          receiptTemplate: ReceiptTemplateStore.instance.current,
        ),
      ),
    );
  }

  Future<void> _onProfileUpdateSubmitted(
    SettingsProfileUpdateSubmitted event,
    Emitter<SettingsState> emit,
  ) async {
    final validation = _validateProfile(event);
    if (validation != null) {
      emit(validation);
      return;
    }

    emit(
      state.copyWith(
        status: SettingsStatus.updating,
        clearFailureMessage: true,
        clearFieldErrors: true,
      ),
    );

    try {
      final profile = await _settingsRepository.updateProfile(
        UpdateProfileRequest(
          fullName: event.fullName,
          phone: event.phone,
        ),
      );

      emit(
        state.copyWith(
          status: SettingsStatus.updateSuccess,
          data: state.data?.copyWith(profile: profile),
          clearFailureMessage: true,
          clearFieldErrors: true,
        ),
      );
    } catch (error) {
      final failure = ErrorHandler.handle(error);
      emit(
        state.copyWith(
          status: SettingsStatus.failure,
          failureMessage: failure.message,
        ),
      );
    }
  }

  Future<void> _onBusinessUpdateSubmitted(
    SettingsBusinessUpdateSubmitted event,
    Emitter<SettingsState> emit,
  ) async {
    final validation = _validateBusiness(event);
    if (validation != null) {
      emit(validation);
      return;
    }

    emit(
      state.copyWith(
        status: SettingsStatus.updating,
        clearFailureMessage: true,
        clearFieldErrors: true,
      ),
    );

    try {
      await _settingsRepository.updateBusiness(
        UpdateBusinessRequest(
          name: event.name,
          email: event.email,
          phone: event.phone,
          address: event.address,
          currency: event.currency,
          logoFile: event.logoFile,
        ),
      );

      final data = await _settingsRepository.loadSettings();
      if (data.business != null) {
        BusinessSettingsStore.instance.apply(data.business!);
      }

      emit(
        state.copyWith(
          status: SettingsStatus.updateSuccess,
          data: data,
          clearFailureMessage: true,
          clearFieldErrors: true,
        ),
      );
    } catch (error) {
      final failure = ErrorHandler.handle(error);
      emit(
        state.copyWith(
          status: SettingsStatus.failure,
          failureMessage: failure.message,
        ),
      );
    }
  }

  Future<void> _onBusinessLogoUpdateSubmitted(
    SettingsBusinessLogoUpdateSubmitted event,
    Emitter<SettingsState> emit,
  ) async {
    final logoError = _validateLogo(event.logoFile);
    if (logoError != null) {
      emit(
        SettingsState(
          status: SettingsStatus.validationError,
          data: state.data,
          logoError: logoError,
        ),
      );
      return;
    }

    emit(
      state.copyWith(
        status: SettingsStatus.updating,
        clearFailureMessage: true,
        clearFieldErrors: true,
      ),
    );

    try {
      final business =
          await _settingsRepository.updateBusinessLogo(event.logoFile);

      BusinessSettingsStore.instance.apply(business);

      emit(
        state.copyWith(
          status: SettingsStatus.updateSuccess,
          data: state.data?.copyWith(business: business),
          clearFailureMessage: true,
          clearFieldErrors: true,
        ),
      );
    } catch (error) {
      final failure = ErrorHandler.handle(error);
      emit(
        state.copyWith(
          status: SettingsStatus.failure,
          failureMessage: failure.message,
        ),
      );
    }
  }

  Future<void> _onLogoutSubmitted(
    SettingsLogoutSubmitted event,
    Emitter<SettingsState> emit,
  ) async {
    emit(
      state.copyWith(
        status: SettingsStatus.updating,
        clearFailureMessage: true,
      ),
    );

    try {
      await _settingsRepository.logout();
      emit(
        state.copyWith(
          status: SettingsStatus.logoutSuccess,
          clearFailureMessage: true,
        ),
      );
    } catch (error) {
      final failure = ErrorHandler.handle(error);
      emit(
        state.copyWith(
          status: SettingsStatus.failure,
          failureMessage: failure.message,
        ),
      );
    }
  }

  SettingsState? _validateProfile(SettingsProfileUpdateSubmitted event) {
    final fullNameError = _validateName(event.fullName, 'Name');
    final phoneError = _validatePhone(event.phone);

    if (fullNameError == null && phoneError == null) return null;

    return SettingsState(
      status: SettingsStatus.validationError,
      data: state.data,
      fullNameError: fullNameError,
      phoneError: phoneError,
    );
  }

  SettingsState? _validateBusiness(SettingsBusinessUpdateSubmitted event) {
    final businessNameError = _validateName(event.name, 'Business name');
    final businessEmailError = _validateEmail(event.email);
    final businessPhoneError = _validatePhone(event.phone);
    final businessAddressError = _validateAddress(event.address);
    final logoError =
        event.logoFile != null ? _validateLogo(event.logoFile!) : null;

    final hasError = businessNameError != null ||
        businessEmailError != null ||
        businessPhoneError != null ||
        businessAddressError != null ||
        logoError != null;

    if (!hasError) return null;

    return SettingsState(
      status: SettingsStatus.validationError,
      data: state.data,
      businessNameError: businessNameError,
      businessEmailError: businessEmailError,
      businessPhoneError: businessPhoneError,
      businessAddressError: businessAddressError,
      logoError: logoError,
    );
  }

  String? _validateName(String value, String label) {
    final trimmed = value.trim();
    if (trimmed.isEmpty) return '$label is required';
    if (trimmed.length < 2) return '$label must be at least 2 characters';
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
    if (digitsOnly.isEmpty) return 'Phone number is required';
    if (digitsOnly.length < 10) {
      return 'Phone number must be at least 10 digits';
    }
    return null;
  }

  String? _validateAddress(String value) {
    final trimmed = value.trim();
    if (trimmed.isEmpty) return 'Business address is required';
    if (trimmed.length < 5) return 'Please enter a valid address';
    return null;
  }

  String? _validateLogo(File logoFile) {
    if (!ImagePickerHelper.isValidImageFile(logoFile)) {
      return 'Please select a valid image (PNG, JPG)';
    }
    if (!ImagePickerHelper.isValidFileSize(logoFile)) {
      return 'Image size must be less than 5MB';
    }
    return null;
  }
}
