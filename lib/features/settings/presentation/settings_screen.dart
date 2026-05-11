// lib/features/settings/presentation/settings_screen.dart
//
// SettingsScreen — TTS speed, restore purchases, version, cross-promo.
//
// SPEC §5 Screen 6, §6 Task 8.

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:package_info_plus/package_info_plus.dart';
import 'package:url_launcher/url_launcher.dart';

import '../../../core/constants/tokens.dart';
import '../../../providers/iap_provider.dart';
import '../../../providers/settings_provider.dart';
import '../../paywall/presentation/paywall_sheet.dart';

class SettingsScreen extends ConsumerStatefulWidget {
  const SettingsScreen({super.key});

  @override
  ConsumerState<SettingsScreen> createState() => _SettingsScreenState();
}

class _SettingsScreenState extends ConsumerState<SettingsScreen> {
  String _version = '';
  bool _isRestoring = false;

  @override
  void initState() {
    super.initState();
    PackageInfo.fromPlatform().then((info) {
      if (mounted) setState(() => _version = '${info.version}+${info.buildNumber}');
    });
  }

  Future<void> _restore() async {
    setState(() => _isRestoring = true);
    try {
      await ref.read(iapProvider.notifier).restore();
      final iap = ref.read(iapProvider);
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(SnackBar(
          content: Text(
            iap.isUnlocked
                ? 'All letters unlocked!'
                : 'No previous purchase found.',
          ),
        ));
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

  Future<void> _launchUrl(String url) async {
    final uri = Uri.parse(url);
    if (await canLaunchUrl(uri)) {
      await launchUrl(uri, mode: LaunchMode.externalApplication);
    }
  }

  @override
  Widget build(BuildContext context) {
    final speed = ref.watch(settingsProvider);
    final iap = ref.watch(iapProvider);

    return Scaffold(
      backgroundColor: kBg,
      appBar: AppBar(
        backgroundColor: kBg,
        elevation: 0,
        iconTheme: const IconThemeData(color: kInk),
        title: const Text(
          'Settings',
          style: TextStyle(
              color: kInk, fontSize: 18, fontWeight: FontWeight.w700),
        ),
      ),
      body: ListView(
        padding: const EdgeInsets.all(kSpaceM),
        children: [
          // TTS Speed
          _sectionHeader('VOICE SPEED'),
          const SizedBox(height: kSpaceS),
          Semantics(
            label: 'Voice speed selector. Current: ${speed.label}',
            child: SegmentedButton<TtsSpeed>(
              segments: TtsSpeed.values
                  .map((s) => ButtonSegment(value: s, label: Text(s.label)))
                  .toList(),
              selected: {speed},
              onSelectionChanged: (selection) {
                ref.read(settingsProvider.notifier).setSpeed(selection.first);
              },
              style: SegmentedButton.styleFrom(
                selectedBackgroundColor: kPrimary,
                selectedForegroundColor: Colors.white,
                foregroundColor: kInkSoft,
              ),
            ),
          ),
          const SizedBox(height: kSpaceXL),

          // Purchases
          _sectionHeader('PURCHASES'),
          const SizedBox(height: kSpaceS),
          if (!iap.isUnlocked)
            _tile(
              icon: Icons.lock_open_rounded,
              iconColor: kPrimary,
              label: 'Unlock All Letters — \$1.99',
              onTap: () => showPaywallSheet(context),
            ),
          _tile(
            icon: Icons.restore_rounded,
            iconColor: kInkSoft,
            label: 'Restore Purchases',
            trailing: _isRestoring
                ? const SizedBox(
                    width: 18,
                    height: 18,
                    child: CircularProgressIndicator(
                        strokeWidth: 2, color: kInkSoft))
                : null,
            onTap: _isRestoring ? null : _restore,
          ),
          if (iap.isUnlocked)
            Container(
              padding: const EdgeInsets.symmetric(
                  horizontal: kSpaceM, vertical: kSpaceS),
              decoration: BoxDecoration(
                color: kAccent.withValues(alpha: 0.1),
                borderRadius: BorderRadius.circular(kRadiusCard),
              ),
              child: const Row(
                children: [
                  Icon(Icons.check_circle_rounded, color: kAccent, size: 20),
                  SizedBox(width: kSpaceS),
                  Text('All letters unlocked',
                      style: TextStyle(color: kAccent, fontWeight: FontWeight.w600)),
                ],
              ),
            ),
          const SizedBox(height: kSpaceXL),

          // Cross-promo
          _sectionHeader('MORE FROM IDEAL INTELLIGENCE'),
          const SizedBox(height: kSpaceS),
          _tile(
            icon: Icons.abc_rounded,
            iconColor: Colors.blue,
            label: 'Sight Words — K-3 Reading',
            subtitle: 'Learn the 220 most common words',
            onTap: () => _launchUrl(
              'https://apps.apple.com/app/id-placeholder-sightwords',
            ),
          ),
          _tile(
            icon: Icons.spellcheck_rounded,
            iconColor: Colors.deepPurple,
            label: 'SpellBee — K-3 Spelling',
            subtitle: 'Grade-by-grade spelling practice',
            onTap: () => _launchUrl(
              'https://apps.apple.com/app/id-placeholder-spellbee',
            ),
          ),
          const SizedBox(height: kSpaceXL),

          // Legal
          _sectionHeader('LEGAL'),
          const SizedBox(height: kSpaceS),
          _tile(
            icon: Icons.privacy_tip_outlined,
            iconColor: kInkSoft,
            label: 'Privacy Policy',
            onTap: () => _launchUrl(
              'https://idealintelligence.app/privacy',
            ),
          ),

          // Version
          const SizedBox(height: kSpaceXL),
          Center(
            child: Text(
              'ABC Phonics v$_version',
              style: const TextStyle(
                color: kInkSoft,
                fontSize: 11,
                fontStyle: FontStyle.italic,
              ),
            ),
          ),
          const SizedBox(height: kSpaceL),
        ],
      ),
    );
  }

  Widget _sectionHeader(String label) {
    return Text(
      label,
      style: const TextStyle(
        color: kInkSoft,
        fontSize: 11,
        fontWeight: FontWeight.w700,
        letterSpacing: 1.5,
      ),
    );
  }

  Widget _tile({
    required IconData icon,
    required Color iconColor,
    required String label,
    String? subtitle,
    Widget? trailing,
    VoidCallback? onTap,
  }) {
    return Padding(
      padding: const EdgeInsets.only(bottom: kSpaceXS),
      child: ListTile(
        contentPadding: const EdgeInsets.symmetric(
            horizontal: kSpaceM, vertical: kSpaceXS),
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(kRadiusCard),
        ),
        tileColor: kPanel,
        leading: Icon(icon, color: iconColor, size: 24),
        title: Text(
          label,
          style: const TextStyle(
              color: kInk, fontSize: 14, fontWeight: FontWeight.w600),
        ),
        subtitle: subtitle != null
            ? Text(subtitle,
                style: const TextStyle(color: kInkSoft, fontSize: 12))
            : null,
        trailing: trailing ??
            (onTap != null
                ? const Icon(Icons.chevron_right_rounded, color: kHairline)
                : null),
        onTap: onTap,
      ),
    );
  }
}
