import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:paytrack/core/error/error_handler.dart';
import 'package:paytrack/features/setting_screen/data/repo/receipt_design_repository.dart';
import 'package:paytrack/features/setting_screen/domain/receipt_design_bloc/receipt_design_event.dart';
import 'package:paytrack/features/setting_screen/domain/receipt_design_bloc/receipt_design_state.dart';

/// Business logic for receipt design screen.
/// Saved design becomes default for all receipt previews/exports.
class ReceiptDesignBloc extends Bloc<ReceiptDesignEvent, ReceiptDesignState> {
  ReceiptDesignBloc({ReceiptDesignRepository? receiptDesignRepository})
      : _receiptDesignRepository =
            receiptDesignRepository ?? ReceiptDesignRepository(),
        super(const ReceiptDesignState()) {
    on<ReceiptDesignStarted>(_onStarted);
    on<ReceiptDesignSaveSubmitted>(_onSaveSubmitted);
  }

  final ReceiptDesignRepository _receiptDesignRepository;

  Future<void> _onStarted(
    ReceiptDesignStarted event,
    Emitter<ReceiptDesignState> emit,
  ) async {
    emit(
      state.copyWith(
        status: ReceiptDesignStatus.loading,
        clearFailureMessage: true,
      ),
    );

    try {
      final template =
          await _receiptDesignRepository.loadAndApplyDefaultTemplate();

      emit(
        state.copyWith(
          status: ReceiptDesignStatus.loaded,
          selectedTemplate: template,
          clearFailureMessage: true,
        ),
      );
    } catch (error) {
      final failure = ErrorHandler.handle(error);
      emit(
        state.copyWith(
          status: ReceiptDesignStatus.failure,
          failureMessage: failure.message,
        ),
      );
    }
  }

  Future<void> _onSaveSubmitted(
    ReceiptDesignSaveSubmitted event,
    Emitter<ReceiptDesignState> emit,
  ) async {
    emit(
      state.copyWith(
        status: ReceiptDesignStatus.saving,
        clearFailureMessage: true,
      ),
    );

    try {
      final saved =
          await _receiptDesignRepository.saveDefaultTemplate(event.template);

      emit(
        state.copyWith(
          status: ReceiptDesignStatus.success,
          selectedTemplate: saved,
          clearFailureMessage: true,
        ),
      );
    } catch (error) {
      final failure = ErrorHandler.handle(error);
      emit(
        state.copyWith(
          status: ReceiptDesignStatus.failure,
          failureMessage: failure.message,
        ),
      );
    }
  }
}
