// lib/providers/iap_provider.dart
//
// IAP entitlement state for the single non-consumable full_unlock.
// Uses in_app_purchase directly — no RevenueCat.
//
// SPEC §6 Task 2 + Task 7, §7, §4 (SharedPreferences key schema).

import 'dart:async';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:in_app_purchase/in_app_purchase.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../purchases/iap_constants.dart';

// ---------------------------------------------------------------------------
// Entitlement state
// ---------------------------------------------------------------------------

class IapState {
  final bool isUnlocked;
  final bool isLoading;
  final String? errorMessage;

  const IapState({
    this.isUnlocked = false,
    this.isLoading = false,
    this.errorMessage,
  });

  IapState copyWith({
    bool? isUnlocked,
    bool? isLoading,
    String? errorMessage,
  }) =>
      IapState(
        isUnlocked: isUnlocked ?? this.isUnlocked,
        isLoading: isLoading ?? this.isLoading,
        errorMessage: errorMessage,
      );
}

// ---------------------------------------------------------------------------
// IapNotifier
// ---------------------------------------------------------------------------

class IapNotifier extends Notifier<IapState> {
  StreamSubscription<List<PurchaseDetails>>? _purchaseSubscription;

  @override
  IapState build() {
    _init();
    ref.onDispose(() => _purchaseSubscription?.cancel());
    return const IapState();
  }

  Future<void> _init() async {
    // 1. Read local entitlement (instant, no network).
    final prefs = await SharedPreferences.getInstance();
    final localUnlock = prefs.getBool(IapPrefsKeys.fullUnlock) ?? false;
    if (localUnlock) {
      state = state.copyWith(isUnlocked: true);
      return; // Already unlocked; no need to listen to store.
    }

    // 2. Listen to purchase stream for runtime purchases + restores.
    final purchaseStream = InAppPurchase.instance.purchaseStream;
    _purchaseSubscription = purchaseStream.listen(
      _handlePurchaseUpdates,
      onError: (dynamic error) {
        state = state.copyWith(
          isLoading: false,
          errorMessage: error.toString(),
        );
      },
    );
  }

  void _handlePurchaseUpdates(List<PurchaseDetails> purchases) async {
    for (final purchase in purchases) {
      if (purchase.productID != IapProductIds.fullUnlock) continue;

      if (purchase.status == PurchaseStatus.purchased ||
          purchase.status == PurchaseStatus.restored) {
        await _grantUnlock();
        await InAppPurchase.instance.completePurchase(purchase);
      } else if (purchase.status == PurchaseStatus.error) {
        state = state.copyWith(
          isLoading: false,
          errorMessage: purchase.error?.message ?? 'Purchase failed.',
        );
        await InAppPurchase.instance.completePurchase(purchase);
      } else if (purchase.status == PurchaseStatus.pending) {
        state = state.copyWith(isLoading: true);
      } else if (purchase.status == PurchaseStatus.canceled) {
        state = state.copyWith(isLoading: false, errorMessage: null);
      }
    }
  }

  Future<void> _grantUnlock() async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setBool(IapPrefsKeys.fullUnlock, true);
    state = state.copyWith(isUnlocked: true, isLoading: false, errorMessage: null);
  }

  /// Initiates a purchase of the full_unlock product.
  Future<void> purchase(ProductDetails product) async {
    state = state.copyWith(isLoading: true, errorMessage: null);
    final param = PurchaseParam(productDetails: product);
    // Non-consumable purchase.
    await InAppPurchase.instance.buyNonConsumable(purchaseParam: param);
    // Result comes back through the purchase stream.
  }

  /// Restores previously purchased non-consumables.
  Future<void> restore() async {
    state = state.copyWith(isLoading: true, errorMessage: null);
    await InAppPurchase.instance.restorePurchases();
    // Result comes back through the purchase stream.
  }

  void clearError() => state = state.copyWith(errorMessage: null);
}

final iapProvider = NotifierProvider<IapNotifier, IapState>(
  IapNotifier.new,
);

// ---------------------------------------------------------------------------
// Product details provider (async — fetches from store)
// ---------------------------------------------------------------------------

final iapProductProvider = FutureProvider<ProductDetails?>((ref) async {
  final available = await InAppPurchase.instance.isAvailable();
  if (!available) return null;

  final response = await InAppPurchase.instance.queryProductDetails(
    {IapProductIds.fullUnlock},
  );
  if (response.productDetails.isEmpty) return null;
  return response.productDetails.first;
});
