import 'package:equatable/equatable.dart';
import 'package:paytrack/core/receipt_template/receipt_template.dart';

sealed class ReceiptDesignEvent extends Equatable {
  const ReceiptDesignEvent();

  @override
  List<Object?> get props => [];
}

/// Loads saved default receipt design from Supabase.
class ReceiptDesignStarted extends ReceiptDesignEvent {
  const ReceiptDesignStarted();
}

/// Saves selected design as default for future receipt generation.
class ReceiptDesignSaveSubmitted extends ReceiptDesignEvent {
  const ReceiptDesignSaveSubmitted({
    required this.template,
  });

  final ReceiptTemplate template;

  @override
  List<Object?> get props => [template];
}
