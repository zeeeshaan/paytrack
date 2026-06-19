import 'package:equatable/equatable.dart';
import 'package:paytrack/core/receipt_template/receipt_template.dart';

enum ReceiptDesignStatus {
  initial,
  loading,
  loaded,
  saving,
  success,
  failure,
}

class ReceiptDesignState extends Equatable {
  const ReceiptDesignState({
    this.status = ReceiptDesignStatus.initial,
    this.selectedTemplate = ReceiptTemplate.classic,
    this.failureMessage,
  });

  final ReceiptDesignStatus status;
  final ReceiptTemplate selectedTemplate;
  final String? failureMessage;

  bool get isLoading =>
      status == ReceiptDesignStatus.loading ||
      status == ReceiptDesignStatus.saving;

  ReceiptDesignState copyWith({
    ReceiptDesignStatus? status,
    ReceiptTemplate? selectedTemplate,
    String? failureMessage,
    bool clearFailureMessage = false,
  }) {
    return ReceiptDesignState(
      status: status ?? this.status,
      selectedTemplate: selectedTemplate ?? this.selectedTemplate,
      failureMessage:
          clearFailureMessage ? null : (failureMessage ?? this.failureMessage),
    );
  }

  @override
  List<Object?> get props => [status, selectedTemplate, failureMessage];
}
