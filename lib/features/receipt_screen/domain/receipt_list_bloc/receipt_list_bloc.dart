import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:paytrack/core/error/error_handler.dart';
import 'package:paytrack/features/receipt_screen/data/repo/receipt_repository.dart';
import 'package:paytrack/features/receipt_screen/domain/receipt_list_bloc/receipt_list_event.dart';
import 'package:paytrack/features/receipt_screen/domain/receipt_list_bloc/receipt_list_state.dart';

class ReceiptListBloc extends Bloc<ReceiptListEvent, ReceiptListState> {
  ReceiptListBloc({ReceiptRepository? receiptRepository})
      : _receiptRepository = receiptRepository ?? ReceiptRepository(),
        super(const ReceiptListState()) {
    on<ReceiptListStarted>(_onLoad);
    on<ReceiptListRefresh>(_onLoad);
  }

  final ReceiptRepository _receiptRepository;

  Future<void> _onLoad(
    ReceiptListEvent event,
    Emitter<ReceiptListState> emit,
  ) async {
    emit(
      state.copyWith(
        status: ReceiptListStatus.loading,
        clearFailureMessage: true,
      ),
    );

    try {
      final receipts = await _receiptRepository.fetchReceipts();
      emit(
        state.copyWith(
          status: ReceiptListStatus.loaded,
          receipts: receipts,
          clearFailureMessage: true,
        ),
      );
    } catch (error) {
      final failure = ErrorHandler.handle(error);
      emit(
        state.copyWith(
          status: ReceiptListStatus.failure,
          failureMessage: failure.message,
        ),
      );
    }
  }
}
