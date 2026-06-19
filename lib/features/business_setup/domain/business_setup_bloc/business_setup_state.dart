import 'package:equatable/equatable.dart';
import 'package:paytrack/features/business_setup/data/models/business_profile.dart';

enum BusinessSetupStatus {
  initial,
  loading,
  validationError,
  success,
  failure,
}

/// State emitted by [BusinessSetupBloc].
class BusinessSetupState extends Equatable {
  const BusinessSetupState({
    this.status = BusinessSetupStatus.initial,
    this.businessProfile,
    this.failureMessage,
    this.nameError,
    this.emailError,
    this.phoneError,
    this.addressError,
    this.logoError,
  });

  final BusinessSetupStatus status;
  final BusinessProfile? businessProfile;
  final String? failureMessage;
  final String? nameError;
  final String? emailError;
  final String? phoneError;
  final String? addressError;
  final String? logoError;

  bool get isLoading => status == BusinessSetupStatus.loading;

  BusinessSetupState copyWith({
    BusinessSetupStatus? status,
    BusinessProfile? businessProfile,
    String? failureMessage,
    String? nameError,
    String? emailError,
    String? phoneError,
    String? addressError,
    String? logoError,
    bool clearBusinessProfile = false,
    bool clearFailureMessage = false,
    bool clearFieldErrors = false,
  }) {
    return BusinessSetupState(
      status: status ?? this.status,
      businessProfile: clearBusinessProfile
          ? null
          : (businessProfile ?? this.businessProfile),
      failureMessage:
          clearFailureMessage ? null : (failureMessage ?? this.failureMessage),
      nameError: clearFieldErrors ? null : (nameError ?? this.nameError),
      emailError: clearFieldErrors ? null : (emailError ?? this.emailError),
      phoneError: clearFieldErrors ? null : (phoneError ?? this.phoneError),
      addressError:
          clearFieldErrors ? null : (addressError ?? this.addressError),
      logoError: clearFieldErrors ? null : (logoError ?? this.logoError),
    );
  }

  @override
  List<Object?> get props => [
        status,
        businessProfile,
        failureMessage,
        nameError,
        emailError,
        phoneError,
        addressError,
        logoError,
      ];
}
