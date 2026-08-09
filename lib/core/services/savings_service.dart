import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import 'package:klip/core/stellar/stellar_provider.dart';
import 'package:stellar_flutter_sdk/stellar_flutter_sdk.dart';

/// Service responsible for managing the isolated savings keypair.
class SavingsService {
  final FlutterSecureStorage _storage;
  static const _savingsSecretKey = 'stellar_savings_secret_key';

  SavingsService({FlutterSecureStorage? storage})
      : _storage = storage ?? const FlutterSecureStorage();

  /// Generates a new random savings keypair and persists it securely.
  Future<KeyPair> createSavingsKeyPair() async {
    final keyPair = KeyPair.random();
    await _storage.write(key: _savingsSecretKey, value: keyPair.secretSeed);
    return keyPair;
  }

  /// Loads the persisted savings keypair if it exists.
  Future<KeyPair?> loadSavingsKeyPair() async {
    final seed = await _storage.read(key: _savingsSecretKey);
    if (seed == null) return null;
    return KeyPair.fromSecretSeed(seed);
  }

  /// Loads the existing savings keypair or creates a new one if none exists.
  Future<KeyPair> getOrCreateSavingsKeyPair() async {
    final existing = await loadSavingsKeyPair();
    if (existing != null) return existing;
    return createSavingsKeyPair();
  }

  /// Deletes the savings secret key from secure storage.
  Future<void> deleteSavingsKeyPair() => _storage.delete(key: _savingsSecretKey);
}

/// Provides the single [SavingsService] instance.
final savingsServiceProvider = Provider<SavingsService>((ref) {
  return SavingsService();
});

/// AsyncNotifier provider managing the active savings keypair.
class SavingsKeypairNotifier extends AsyncNotifier<KeyPair> {
  @override
  Future<KeyPair> build() async {
    final service = ref.read(savingsServiceProvider);
    return service.getOrCreateSavingsKeyPair();
  }

  Future<void> clear() async {
    final service = ref.read(savingsServiceProvider);
    await service.deleteSavingsKeyPair();
    ref.invalidateSelf();
  }
}

final savingsKeypairProvider =
    AsyncNotifierProvider<SavingsKeypairNotifier, KeyPair>(
  SavingsKeypairNotifier.new,
);

/// Fetches XLM balance for the active savings account.
final savingsXlmBalanceProvider = FutureProvider<String?>((ref) async {
  final savingsKeypairAsync = ref.watch(savingsKeypairProvider);
  return savingsKeypairAsync.when(
    data: (keypair) async {
      try {
        final service = ref.read(stellarServiceProvider);
        final balances = await service.getBalances(keypair.accountId);
        final native = balances.firstWhere(
          (b) => b.assetType == 'native',
          orElse: () => throw StateError('No native balance'),
        );
        return native.balance;
      } catch (_) {
        return null; // Account unfunded or error
      }
    },
    loading: () => null,
    error: (_, __) => null,
  );
});
