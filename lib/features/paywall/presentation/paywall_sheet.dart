// lib/features/paywall/presentation/paywall_sheet.dart
//
// PaywallSheet — single IAP, $1.99 non-consumable, no subscription.
// Restore Purchases required by Apple App Store Review Guidelines 3.1.1.
//
// SPEC §5 Screen 5, §6 Task 7, §7.

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/constants/tokens.dart';
import '../../../providers/iap_provider.dart';

/// Convenience function — call from anywhere to show the paywall.
Future<void> showPaywallSheet(BuildContext context) {
  return showModalBottomSheet<void>(
    context: context,
    backgroundColor: Colors.transparent,
    isScrollControlled: true,
    builder: (_) => const PaywallSheet(),
  );
}

class PaywallSheet extends ConsumerStatefulWidget {
  const PaywallSheet({super.key});

  @override
  ConsumerState<PaywallSheet> createState() => _PaywallSheetState();
}

class _PaywallSheetState extends ConsumerState<PaywallSheet> {
  bool _isRestoring = false;

  Future<void> _onPurchase() async {
    final product = ref.read(iapProductProvider).asData?.value;
    if (product == null) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
            content: Text('Store unavailable — please try again later.')),
      );
      return;
    }
    await ref.read(iapProvider.notifier).purchase(product);
  }

  Future<void> _onRestore() async {
    setState(() => _isRestoring = true);
    try {
      await ref.read(iapProvider.notifier).restore();
      // Success / no-purchase feedback handled via iapProvider state change.
      final iap = ref.read(iapProvider);
      if (mounted) {
        if (iap.isUnlocked) {
          HapticFeedback.heavyImpact();
          Navigator.of(context).pop();
        } else {
          ScaffoldMessenger.of(context).showSnackBar(
            const SnackBar(content: Text('No previous purchase found.')),
          );
        }
      }
    } catch (_) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Restore failed — try again.')),
        );
      }
    } finally {
      if (mounted) setState(() => _isRestoring = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final iap = ref.watch(iapProvider);
    final productAsync = ref.watch(iapProductProvider);
    final product = productAsync.asData?.value;

    // Dismiss automatically if purchase succeeds while sheet is open.
    if (iap.isUnlocked) {
      WidgetsBinding.instance.addPostFrameCallback((_) {
        if (mounted) Navigator.of(context).pop();
      });
    }

    final priceString = product?.price ?? r'$1.99';

    return Container(
      decoration: const BoxDecoration(
        color: kBg,
        borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
      ),
      padding: EdgeInsets.only(
        bottom: MediaQuery.of(context).padding.bottom + kSpaceM,
      ),
      child: SingleChildScrollView(
        padding: const EdgeInsets.symmetric(
          horizontal: kSpaceM,
          vertical: kSpaceL,
        ),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            // Drag handle
            Container(
              width: 40,
              height: 4,
              decoration: BoxDecoration(
                color: kHairline,
                borderRadius: BorderRadius.circular(999),
              ),
            ),
            const SizedBox(height: kSpaceL),

            // Icon
            Container(
              width: 80,
              height: 80,
              decoration: BoxDecoration(
                color: kPrimary.withValues(alpha: 0.15),
                shape: BoxShape.circle,
              ),
              child: const Center(
                child: Text('🔤', style: TextStyle(fontSize: 40)),
              ),
            ),
            const SizedBox(height: kSpaceM),

            // Headline
            const Text(
              'Unlock All 36 Letter Sounds',
              style: TextStyle(
                color: kInk,
                fontSize: 22,
                fontWeight: FontWeight.w900,
              ),
              textAlign: TextAlign.center,
            ),
            const SizedBox(height: kSpaceS),
            Text(
              'One time · No subscription · Yours forever',
              style: const TextStyle(
                color: kInkSoft,
                fontSize: 13,
                fontStyle: FontStyle.italic,
              ),
              textAlign: TextAlign.center,
            ),
            const SizedBox(height: kSpaceL),

            // Feature list
            _feature('Letters N through Z (13 letters)'),
            _feature('10 letter pairs: ch, sh, th, wh, ph, ng, ck, qu, bl, br'),
            _feature('Sounds, tracing, and match game for every letter'),
            const SizedBox(height: kSpaceL),

            // CTA
            Semantics(
              button: true,
              label: 'Unlock all letters for $priceString, one-time purchase',
              child: SizedBox(
                width: double.infinity,
                child: FilledButton(
                  onPressed: iap.isLoading ? null : _onPurchase,
                  style: FilledButton.styleFrom(
                    backgroundColor: kPrimary,
                    padding: const EdgeInsets.symmetric(vertical: kSpaceM + 4),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(kRadiusButton),
                    ),
                  ),
                  child: iap.isLoading
                      ? const SizedBox(
                          width: 22,
                          height: 22,
                          child: CircularProgressIndicator(
                              strokeWidth: 2, color: Colors.white),
                        )
                      : Text(
                          'Unlock All Letters — $priceString',
                          style: const TextStyle(
                            fontSize: 16,
                            fontWeight: FontWeight.w800,
                            letterSpacing: 0.5,
                          ),
                        ),
                ),
              ),
            ),

            if (iap.errorMessage != null)
              Padding(
                padding: const EdgeInsets.only(top: kSpaceS),
                child: Text(
                  iap.errorMessage!,
                  style: const TextStyle(color: kError, fontSize: 12),
                  textAlign: TextAlign.center,
                ),
              ),

            const SizedBox(height: kSpaceS),

            // Restore Purchases — mandatory per Apple guidelines
            Semantics(
              button: true,
              label: 'Restore previous purchases',
              child: GestureDetector(
                onTap: _isRestoring ? null : _onRestore,
                child: Container(
                  height: 44,
                  alignment: Alignment.center,
                  child: _isRestoring
                      ? const SizedBox(
                          width: 18,
                          height: 18,
                          child: CircularProgressIndicator(
                              strokeWidth: 2, color: kInkSoft),
                        )
                      : const Text(
                          'Restore Purchases',
                          style: TextStyle(
                            color: kInkSoft,
                            fontSize: 13,
                            fontStyle: FontStyle.italic,
                          ),
                        ),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _feature(String text) {
    return Padding(
      padding: const EdgeInsets.only(bottom: kSpaceS),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Text('✓  ',
              style: TextStyle(
                  color: kAccent, fontSize: 15, fontWeight: FontWeight.w700)),
          Expanded(
            child: Text(
              text,
              style: const TextStyle(color: kInk, fontSize: 14),
            ),
          ),
        ],
      ),
    );
  }
}
