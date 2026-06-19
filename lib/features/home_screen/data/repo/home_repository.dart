import 'package:paytrack/core/business/business_settings_store.dart';
import 'package:paytrack/core/error/error_handler.dart';
import 'package:paytrack/features/authentication/data/models/user_profile.dart';
import 'package:paytrack/features/business_setup/data/repo/business_repository.dart';
import 'package:paytrack/features/home_screen/data/models/home_summary.dart';
import 'package:paytrack/features/receipt_screen/data/models/receipt_item.dart';
import 'package:paytrack/features/receipt_screen/data/repo/receipt_repository.dart';
import 'package:paytrack/features/setting_screen/data/repo/profile_repository.dart';

class HomeRepository {
  HomeRepository({
    ProfileRepository? profileRepository,
    BusinessRepository? businessRepository,
    ReceiptRepository? receiptRepository,
  })  : _profileRepository = profileRepository ?? ProfileRepository(),
        _businessRepository = businessRepository ?? BusinessRepository(),
        _receiptRepository = receiptRepository ?? ReceiptRepository();

  final ProfileRepository _profileRepository;
  final BusinessRepository _businessRepository;
  final ReceiptRepository _receiptRepository;

  Future<HomeSummary> loadHomeSummary() async {
    try {
      final profile = await _profileRepository.getProfile();
      final business = await _businessRepository.getBusinessProfile();

      BusinessSettingsStore.instance.apply(business);

      final received = await _safeReceivedThisMonth();
      final pending = await _safePendingTotal();
      final recent = await _safeRecentReceipts();

      return HomeSummary(
        userName: profile.fullName.isNotEmpty ? profile.fullName : 'User',
        userInitials: ReceiptItem.initialsFrom(profile.fullName),
        currencyCode: business.currency,
        receivedThisMonth: received,
        pendingTotal: pending,
        recentReceipts: recent,
      );
    } catch (error, stackTrace) {
      throw ErrorHandler.toException(error, stackTrace);
    }
  }

  Future<double> _safeReceivedThisMonth() async {
    try {
      return await _receiptRepository.sumReceivedThisMonth();
    } catch (_) {
      return 0;
    }
  }

  Future<double> _safePendingTotal() async {
    try {
      return await _receiptRepository.sumPendingTotal();
    } catch (_) {
      return 0;
    }
  }

  Future<List<ReceiptItem>> _safeRecentReceipts() async {
    try {
      return await _receiptRepository.fetchReceipts(limit: 4);
    } catch (_) {
      return const [];
    }
  }
}
