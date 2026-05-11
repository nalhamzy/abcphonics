// lib/providers/settings_provider.dart
//
// TTS speed preference backed by SharedPreferences.
// Key: ap_tts_speed — one of 'slow', 'normal', 'fast'.
// Default: 'normal'.
//
// SPEC §6 Task 2, §8 (SettingsScreen).

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:shared_preferences/shared_preferences.dart';

enum TtsSpeed { slow, normal, fast }

extension TtsSpeedExt on TtsSpeed {
  String get prefsValue => name; // 'slow', 'normal', 'fast'

  String get label {
    switch (this) {
      case TtsSpeed.slow:
        return 'Slow';
      case TtsSpeed.normal:
        return 'Normal';
      case TtsSpeed.fast:
        return 'Fast';
    }
  }

  /// flutter_tts speech rate: 0.0 – 1.0.
  double get ttsRate {
    switch (this) {
      case TtsSpeed.slow:
        return 0.3;
      case TtsSpeed.normal:
        return 0.5;
      case TtsSpeed.fast:
        return 0.7;
    }
  }
}

const _kPrefKey = 'ap_tts_speed';

class SettingsNotifier extends Notifier<TtsSpeed> {
  @override
  TtsSpeed build() {
    _load();
    return TtsSpeed.normal;
  }

  Future<void> _load() async {
    final prefs = await SharedPreferences.getInstance();
    final raw = prefs.getString(_kPrefKey);
    if (raw == null) return;
    final speed = TtsSpeed.values.where((s) => s.prefsValue == raw).firstOrNull;
    if (speed != null) state = speed;
  }

  Future<void> setSpeed(TtsSpeed speed) async {
    state = speed;
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString(_kPrefKey, speed.prefsValue);
  }
}

final settingsProvider = NotifierProvider<SettingsNotifier, TtsSpeed>(
  SettingsNotifier.new,
);
