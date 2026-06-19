import 'package:flutter/foundation.dart';
import 'package:paytrack/core/receipt_mode/receipt_mode.dart';
import 'package:paytrack/features/setting_screen/data/repo/receipt_mode_repository.dart';

class ReceiptModeStore extends ChangeNotifier {
  ReceiptModeStore._();

  static final ReceiptModeStore instance = ReceiptModeStore._();

  ReceiptMode? _mode;
  bool _loaded = false;

  ReceiptMode? get mode => _mode;

  bool get isConfigured => _mode != null;

  bool get isLoaded => _loaded;

  Future<void> ensureLoaded({ReceiptModeRepository? repository}) async {
    if (_loaded) return;
    final repo = repository ?? ReceiptModeRepository();
    try {
      _mode = await repo.getReceiptMode();
    } catch (_) {
      _mode = null;
    }
    _loaded = true;
    notifyListeners();
  }

  Future<void> save(
    ReceiptMode mode, {
    ReceiptModeRepository? repository,
  }) async {
    final repo = repository ?? ReceiptModeRepository();
    _mode = mode;
    _loaded = true;
    notifyListeners();
    try {
      await repo.saveReceiptMode(mode);
    } catch (_) {
      // Keep local choice even if Supabase column is missing.
    }
  }

  void apply(ReceiptMode? mode) {
    _mode = mode;
    _loaded = true;
    notifyListeners();
  }
}
