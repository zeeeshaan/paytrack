import 'package:equatable/equatable.dart';
import 'package:paytrack/features/business_setup/data/models/business_profile.dart';
import 'package:paytrack/features/receipt_screen/data/models/receipt_item.dart';

enum CreateReceiptStatus {
  initial,
  loadingBusiness,
  ready,
  saving,
  success,
  failure,
}

class CreateReceiptState extends Equatable {
  const CreateReceiptState({
    this.status = CreateReceiptStatus.initial,
    this.business,
    this.savedReceipt,
    this.failureMessage,
  });

  final CreateReceiptStatus status;
  final BusinessProfile? business;
  final ReceiptItem? savedReceipt;
  final String? failureMessage;

  CreateReceiptState copyWith({
    CreateReceiptStatus? status,
    BusinessProfile? business,
    ReceiptItem? savedReceipt,
    String? failureMessage,
    bool clearFailureMessage = false,
    bool clearSavedReceipt = false,
  }) {
    return CreateReceiptState(
      status: status ?? this.status,
      business: business ?? this.business,
      savedReceipt: clearSavedReceipt ? null : savedReceipt ?? this.savedReceipt,
      failureMessage:
          clearFailureMessage ? null : failureMessage ?? this.failureMessage,
    );
  }

  @override
  List<Object?> get props => [status, business, savedReceipt, failureMessage];
}
