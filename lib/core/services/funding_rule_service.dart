import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:klip/core/services/savings_service.dart';
import 'package:klip/core/stellar/stellar_service.dart';
import 'package:shared_preferences/shared_preferences.dart';

/// Service responsible for computing and executing auto-save funding rules after outgoing payments.
class FundingRuleService {
  final SharedPreferences _prefs;
  static const _keyEnabled = 'auto_save_enabled';
  static const _keyPercentage = 'auto_save_percentage';

  FundingRuleService(this._prefs);

  bool isEnabled() => _prefs.getBool(_keyEnabled) ?? true;

  double getPercentage() => _prefs.getDouble(_keyPercentage) ?? 10.0;

  Future<void> setEnabled(bool enabled) => _prefs.setBool(_keyEnabled, enabled);

  Future<void> setPercentage(double percentage) =>
      _prefs.setDouble(_keyPercentage, percentage);

  /// Computes auto-save percentage and transfers XLM from main wallet to savings wallet.
  Future<void> processAutoSave({
    required String paymentAmount,
    required StellarService stellarService,
  }) async {
    if (!isEnabled()) return;

    final parsedAmount = double.tryParse(paymentAmount);
    if (parsedAmount == null || parsedAmount <= 0) return;

    final percentage = getPercentage();
    final autoSaveAmount = (parsedAmount * (percentage / 100.0)).toStringAsFixed(5);

    final keyPair = await stellarService.loadKeyPair();
    if (keyPair == null) return;

    final savingsService = SavingsService();
    final savingsKeyPair = await savingsService.getOrCreateSavingsKeyPair();

    try {
      await stellarService.sendPaymentFromKeyPair(
        senderKeyPair: keyPair,
        destinationId: savingsKeyPair.accountId,
        amount: autoSaveAmount,
        memo: 'Auto-Save $percentage%',
      );
    } catch (_) {
      // Best-effort auto-save execution
    }
  }
}

final fundingRuleServiceProvider = Provider<FundingRuleService>((ref) {
  throw UnimplementedError('SharedPreferences instance must be overridden');
});
