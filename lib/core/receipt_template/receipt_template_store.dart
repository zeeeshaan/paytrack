import 'package:flutter/foundation.dart';
import 'receipt_template.dart';

class ReceiptTemplateStore extends ChangeNotifier {
  ReceiptTemplateStore._();

  static final ReceiptTemplateStore instance = ReceiptTemplateStore._();

  ReceiptTemplate _current = ReceiptTemplate.classic;

  ReceiptTemplate get current => _current;

  void update(ReceiptTemplate template) {
    _current = template;
    notifyListeners();
  }
}
