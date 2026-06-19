import 'package:equatable/equatable.dart';

abstract class ReceiptListEvent extends Equatable {
  const ReceiptListEvent();

  @override
  List<Object?> get props => [];
}

class ReceiptListStarted extends ReceiptListEvent {
  const ReceiptListStarted();
}

class ReceiptListRefresh extends ReceiptListEvent {
  const ReceiptListRefresh();
}
