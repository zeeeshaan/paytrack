import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:paytrack/core/error/error_handler.dart';
import 'package:paytrack/features/business_setup/data/repo/business_repository.dart';
import 'package:paytrack/features/receipt_screen/data/repo/receipt_repository.dart';
import 'package:paytrack/features/receipt_screen/domain/create_receipt_bloc/create_receipt_event.dart';
import 'package:paytrack/features/receipt_screen/domain/create_receipt_bloc/create_receipt_state.dart';

class CreateReceiptBloc extends Bloc<CreateReceiptEvent, CreateReceiptState> {
  CreateReceiptBloc({
    BusinessRepository? businessRepository,
    ReceiptRepository? receiptRepository,
  })  : _businessRepository = businessRepository ?? BusinessRepository(),
        _receiptRepository = receiptRepository ?? ReceiptRepository(),
        super(const CreateReceiptState()) {
    on<CreateReceiptStarted>(_onStarted);
    on<CreateReceiptSubmitted>(_onSubmitted);
  }

  final BusinessRepository _businessRepository;
  final ReceiptRepository _receiptRepository;

  Future<void> _onStarted(
    CreateReceiptStarted event,
    Emitter<CreateReceiptState> emit,
  ) async {
    emit(
      state.copyWith(
        status: CreateReceiptStatus.loadingBusiness,
        clearFailureMessage: true,
      ),
    );

    try {
      final business = await _businessRepository.getBusinessProfile();
      emit(
        state.copyWith(
          status: CreateReceiptStatus.ready,
          business: business,
          clearFailureMessage: true,
        ),
      );
    } catch (error) {
      final failure = ErrorHandler.handle(error);
      emit(
        state.copyWith(
          status: CreateReceiptStatus.failure,
          failureMessage: failure.message,
        ),
      );
    }
  }

  Future<void> _onSubmitted(
    CreateReceiptSubmitted event,
    Emitter<CreateReceiptState> emit,
  ) async {
    emit(
      state.copyWith(
        status: CreateReceiptStatus.saving,
        clearFailureMessage: true,
        clearSavedReceipt: true,
      ),
    );

    try {
      final saved = await _receiptRepository.createReceipt(event.request);
      emit(
        state.copyWith(
          status: CreateReceiptStatus.success,
          savedReceipt: saved,
          clearFailureMessage: true,
        ),
      );
    } catch (error) {
      final failure = ErrorHandler.handle(error);
      emit(
        state.copyWith(
          status: CreateReceiptStatus.failure,
          failureMessage: failure.message,
        ),
      );
    }
  }
}
