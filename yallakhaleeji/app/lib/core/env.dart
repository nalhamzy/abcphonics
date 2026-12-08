import 'package:flutter/foundation.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

/// Build-time configuration, passed with `--dart-define`. Only public values
/// belong here: the app ships no secret keys (SPEC §7, §13).
abstract final class Env {
  static const String supabaseUrl = String.fromEnvironment('SUPABASE_URL');
  static const String supabasePublishableKey = String.fromEnvironment(
    'SUPABASE_PUBLISHABLE_KEY',
  );

  static bool get hasBackend =>
      supabaseUrl.isNotEmpty && supabasePublishableKey.isNotEmpty;
}

/// Connects to Supabase and silently creates an anonymous account on first
/// run (SPEC §4 Flow A step 7, F12). Does nothing in builds without backend
/// configuration, and never blocks or fails app start: the app is fully
/// usable offline.
Future<void> startBackend() async {
  if (!Env.hasBackend) return;
  try {
    await Supabase.initialize(
      url: Env.supabaseUrl,
      publishableKey: Env.supabasePublishableKey,
    );
    final auth = Supabase.instance.client.auth;
    if (auth.currentSession == null) await auth.signInAnonymously();
  } on Exception catch (e) {
    // Offline or backend down: retried on the next start.
    debugPrint('backend start failed: $e');
  }
}
