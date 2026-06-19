import 'package:equatable/equatable.dart';
import 'package:paytrack/features/receipt_screen/data/models/create_receipt_request.dart';

abstract class CreateReceiptEvent extends Equatable {
  const CreateReceiptEvent();

  @override
  List<Object?> get props => [];
}

class CreateReceiptStarted extends CreateReceiptEvent {
  const CreateReceiptStarted();
}

class CreateReceiptSubmitted extends CreateReceiptEvent {
  const CreateReceiptSubmitted(this.request);

  final CreateReceiptRequest request;

  @override
  List<Object?> get props => [request];
}
