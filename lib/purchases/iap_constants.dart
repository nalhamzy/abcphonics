// lib/purchases/iap_constants.dart
//
// SPEC §7 — single non-consumable product for ABC Phonics.
// Product ID is namespaced per app (com.idealai.abcphonics.*) so it cannot
// conflict with SpellBee, Sight Words, or Times Tables IDs.

/// Product IDs registered in App Store Connect + Google Play Console.
class IapProductIds {
  IapProductIds._();

  /// Non-consumable, $1.99. Unlocks letters N-Z + all 10 digraphs.
  static const String fullUnlock = 'com.idealai.abcphonics.full_unlock';
}

/// SharedPreferences key written on successful purchase or restore.
class IapPrefsKeys {
  IapPrefsKeys._();

  static const String fullUnlock = 'ap_iap_full_unlock';
}
