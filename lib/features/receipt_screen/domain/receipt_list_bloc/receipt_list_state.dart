import 'package:equatable/equatable.dart';
import 'package:paytrack/features/receipt_screen/data/models/receipt_item.dart';

enum ReceiptListStatus { initial, loading, loaded, failure }

class ReceiptListState extends Equatable {
  const ReceiptListState({
    this.status = ReceiptListStatus.initial,
    this.receipts = const [],
    this.failureMessage,
  });

  final ReceiptListStatus status;
  final List<ReceiptItem> receipts;
  final String? failureMessage;

  ReceiptListState copyWith({
    ReceiptListStatus? status,
    List<ReceiptItem>? receipts,
    String? failureMessage,
    bool clearFailureMessage = false,
  }) {
    return ReceiptListState(
      status: status ?? this.status,
      receipts: receipts ?? this.receipts,
      failureMessage:
          clearFailureMessage ? null : failureMessage ?? this.failureMessage,
    );
  }

  @override
  List<Object?> get props => [status, receipts, failureMessage];
}
