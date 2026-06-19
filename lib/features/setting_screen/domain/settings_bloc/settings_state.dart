import 'package:equatable/equatable.dart';
import 'package:paytrack/features/setting_screen/data/models/settings_data.dart';

enum SettingsStatus {
  initial,
  loading,
  loaded,
  updating,
  updateSuccess,
  logoutSuccess,
  validationError,
  failure,
}

class SettingsState extends Equatable {
  const SettingsState({
    this.status = SettingsStatus.initial,
    this.data,
    this.failureMessage,
    this.fullNameError,
    this.phoneError,
    this.businessNameError,
    this.businessEmailError,
    this.businessPhoneError,
    this.businessAddressError,
    this.logoError,
  });

  final SettingsStatus status;
  final SettingsData? data;
  final String? failureMessage;
  final String? fullNameError;
  final String? phoneError;
  final String? businessNameError;
  final String? businessEmailError;
  final String? businessPhoneError;
  final String? businessAddressError;
  final String? logoError;

  bool get isLoading =>
      status == SettingsStatus.loading || status == SettingsStatus.updating;

  SettingsState copyWith({
    SettingsStatus? status,
    SettingsData? data,
    String? failureMessage,
    String? fullNameError,
    String? phoneError,
    String? businessNameError,
    String? businessEmailError,
    String? businessPhoneError,
    String? businessAddressError,
    String? logoError,
    bool clearFailureMessage = false,
    bool clearFieldErrors = false,
  }) {
    return SettingsState(
      status: status ?? this.status,
      data: data ?? this.data,
      failureMessage:
          clearFailureMessage ? null : (failureMessage ?? this.failureMessage),
      fullNameError:
          clearFieldErrors ? null : (fullNameError ?? this.fullNameError),
      phoneError: clearFieldErrors ? null : (phoneError ?? this.phoneError),
      businessNameError: clearFieldErrors
          ? null
          : (businessNameError ?? this.businessNameError),
      businessEmailError: clearFieldErrors
          ? null
          : (businessEmailError ?? this.businessEmailError),
      businessPhoneError: clearFieldErrors
          ? null
          : (businessPhoneError ?? this.businessPhoneError),
      businessAddressError: clearFieldErrors
          ? null
          : (businessAddressError ?? this.businessAddressError),
      logoError: clearFieldErrors ? null : (logoError ?? this.logoError),
    );
  }

  @override
  List<Object?> get props => [
        status,
        data,
        failureMessage,
        fullNameError,
        phoneError,
        businessNameError,
        businessEmailError,
        businessPhoneError,
        businessAddressError,
        logoError,
      ];
}
