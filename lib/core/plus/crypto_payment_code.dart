import 'dart:convert';
import 'dart:math';

import 'package:watch_app/core/hive/safe_box.dart';

/// Unique payment memo so a crypto transfer maps to ONE account.
///
/// Flow:
/// 1. Logged-in user opens AniAura+ → gets a code like `AA-K7M2-9QPX`
/// 2. They send crypto with that exact text in the memo/note field
/// 3. You (or a bot) confirm the tx → redeem code → Plus unlocks
///
/// Wrong people almost never match: code is random, single-use, and expires.
class CryptoPaymentCode {
  CryptoPaymentCode._();

  static const _boxName = 'plus_payment';
  static const _codeKey = 'code';
  static const _userKey = 'userId';
  static const _createdKey = 'createdMs';
  static const _usedKey = 'used';

  /// How long a pending code stays valid.
  static const Duration validity = Duration(hours: 48);

  /// Human-readable amount label (you set the real wallet amount).
  static const String amountHint = 'Amount you publish (e.g. 3 USDT)';

  /// Your receive address — set when you have a wallet (TRC20/ERC20/etc.).
  /// Leave empty until you paste it; the UI will say "ask owner for address".
  static const String walletAddress = String.fromEnvironment(
    'PLUS_CRYPTO_WALLET',
    defaultValue: '',
  );

  static const String networkHint = String.fromEnvironment(
    'PLUS_CRYPTO_NETWORK',
    defaultValue: 'USDT (confirm network with owner before sending)',
  );

  static Future<dynamic> _box() => openBoxSafely(_boxName);

  /// Create or return the current pending code for [userId].
  static Future<PaymentCodeInfo> codeForUser(String userId) async {
    final box = await _box();
    final existing = box.get(_codeKey) as String?;
    final existingUser = box.get(_userKey) as String?;
    final createdMs = box.get(_createdKey) as int?;
    final used = box.get(_usedKey) == true;

    if (existing != null &&
        existingUser == userId &&
        !used &&
        createdMs != null &&
        DateTime.now().millisecondsSinceEpoch - createdMs <
            validity.inMilliseconds) {
      return PaymentCodeInfo(
        code: existing,
        userId: userId,
        created: DateTime.fromMillisecondsSinceEpoch(createdMs),
        used: false,
      );
    }

    final code = _generate(userId);
    final now = DateTime.now().millisecondsSinceEpoch;
    await box.put(_codeKey, code);
    await box.put(_userKey, userId);
    await box.put(_createdKey, now);
    await box.put(_usedKey, false);
    return PaymentCodeInfo(
      code: code,
      userId: userId,
      created: DateTime.fromMillisecondsSinceEpoch(now),
      used: false,
    );
  }

  static Future<void> markUsed() async {
    final box = await _box();
    await box.put(_usedKey, true);
  }

  /// Owner/admin redeem after seeing the memo on-chain.
  /// Returns null on success, or an error message.
  static Future<String?> redeem({
    required String code,
    required String expectedUserId,
  }) async {
    final box = await _box();
    final stored = box.get(_codeKey) as String?;
    final user = box.get(_userKey) as String?;
    final used = box.get(_usedKey) == true;
    final createdMs = box.get(_createdKey) as int?;

    if (stored == null || user == null) return 'No pending payment code';
    if (used) return 'This code was already used';
    if (user != expectedUserId) return 'Code belongs to a different account';
    if (stored.toUpperCase() != code.trim().toUpperCase()) {
      return 'Code does not match';
    }
    if (createdMs == null ||
        DateTime.now().millisecondsSinceEpoch - createdMs >
            validity.inMilliseconds) {
      return 'Code expired — generate a new one';
    }
    await box.put(_usedKey, true);
    return null;
  }

  static String _generate(String userId) {
    final r = Random.secure();
    const alphabet = 'ABCDEFGHJKLMNPQRSTUVWXYZ23456789'; // no 0/O/1/I
    String chunk(int n) =>
        List.generate(n, (_) => alphabet[r.nextInt(alphabet.length)]).join();
    // Mix a short fingerprint of userId so codes are not pure random guessable
    // across a dump, but still human-typable.
    final dig = base64Url
        .encode(utf8.encode(userId))
        .replaceAll(RegExp(r'[^A-Za-z0-9]'), '')
        .toUpperCase();
    final mix = dig.length >= 2 ? dig.substring(0, 2) : chunk(2);
    return 'AA-${chunk(2)}$mix-${chunk(4)}';
  }
}

class PaymentCodeInfo {
  const PaymentCodeInfo({
    required this.code,
    required this.userId,
    required this.created,
    required this.used,
  });

  final String code;
  final String userId;
  final DateTime created;
  final bool used;

  DateTime get expiresAt => created.add(CryptoPaymentCode.validity);
}
