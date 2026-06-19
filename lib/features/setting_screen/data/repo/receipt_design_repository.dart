import 'package:paytrack/core/receipt_template/receipt_template.dart';
import 'package:paytrack/core/receipt_template/receipt_template_store.dart';
import 'package:paytrack/features/setting_screen/data/repo/user_preferences_repository.dart';

/// Loads/saves default receipt design and keeps [ReceiptTemplateStore] in sync.
/// Receipt screens read from [ReceiptTemplateStore.instance.current].
class ReceiptDesignRepository {
  ReceiptDesignRepository({UserPreferencesRepository? userPreferencesRepository})
      : _userPreferencesRepository =
            userPreferencesRepository ?? UserPreferencesRepository();

  final UserPreferencesRepository _userPreferencesRepository;

  ReceiptTemplate get currentTemplate => ReceiptTemplateStore.instance.current;

  /// Call on app start so generated receipts use saved default design.
  Future<ReceiptTemplate> loadAndApplyDefaultTemplate() async {
    final template = await _userPreferencesRepository.getReceiptTemplate();
    ReceiptTemplateStore.instance.update(template);
    return template;
  }

  Future<ReceiptTemplate> getDefaultTemplate() {
    return _userPreferencesRepository.getReceiptTemplate();
  }

  /// Saves design to Supabase and applies it to in-memory store immediately.
  Future<ReceiptTemplate> saveDefaultTemplate(ReceiptTemplate template) async {
    final saved = await _userPreferencesRepository.saveReceiptTemplate(template);
    ReceiptTemplateStore.instance.update(saved);
    return saved;
  }
}
