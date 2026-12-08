import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../domain/learner.dart';

/// Device-local choices from onboarding and Profile (SPEC F1).
class AppSettings {
  const AppSettings({
    this.language,
    this.job,
    this.country,
    this.reminderMinutes = defaultReminderMinutes,
    this.onboardingDone = false,
    this.showArabic = false,
    this.firstOpenedAt,
  });

  /// 21:00 local (SPEC §4 Flow A step 6).
  static const int defaultReminderMinutes = 21 * 60;

  /// Null until the learner picks one; the UI then follows the phone locale.
  final LearnerLanguage? language;
  final Job? job;
  final Country? country;

  /// Minutes after local midnight.
  final int reminderMinutes;
  final bool onboardingDone;

  /// Show Arabic script under the pronunciation spelling. Off by default
  /// (SPEC F3): most learners cannot read it.
  final bool showArabic;
  final DateTime? firstOpenedAt;
}

/// Overridden in `main` with the loaded instance.
final sharedPreferencesProvider = Provider<SharedPreferences>(
  (ref) => throw UnimplementedError('override in main()'),
);

final settingsProvider = NotifierProvider<SettingsNotifier, AppSettings>(
  SettingsNotifier.new,
);

class SettingsNotifier extends Notifier<AppSettings> {
  static const _language = 'language';
  static const _job = 'job';
  static const _country = 'country';
  static const _reminder = 'reminder_minutes';
  static const _onboardingDone = 'onboarding_done';
  static const _showArabic = 'show_arabic';
  static const _firstOpenedAt = 'first_opened_at';

  SharedPreferences get _prefs => ref.read(sharedPreferencesProvider);

  @override
  AppSettings build() {
    final prefs = ref.watch(sharedPreferencesProvider);
    var firstOpened = prefs.getInt(_firstOpenedAt);
    if (firstOpened == null) {
      firstOpened = DateTime.now().millisecondsSinceEpoch;
      prefs.setInt(_firstOpenedAt, firstOpened);
    }
    return AppSettings(
      language: LearnerLanguage.fromCode(prefs.getString(_language)),
      job: Job.fromName(prefs.getString(_job)),
      country: Country.fromName(prefs.getString(_country)),
      reminderMinutes:
          prefs.getInt(_reminder) ?? AppSettings.defaultReminderMinutes,
      onboardingDone: prefs.getBool(_onboardingDone) ?? false,
      showArabic: prefs.getBool(_showArabic) ?? false,
      firstOpenedAt: DateTime.fromMillisecondsSinceEpoch(firstOpened),
    );
  }

  AppSettings _with({
    LearnerLanguage? language,
    Job? job,
    Country? country,
    int? reminderMinutes,
    bool? onboardingDone,
    bool? showArabic,
  }) => AppSettings(
    language: language ?? state.language,
    job: job ?? state.job,
    country: country ?? state.country,
    reminderMinutes: reminderMinutes ?? state.reminderMinutes,
    onboardingDone: onboardingDone ?? state.onboardingDone,
    showArabic: showArabic ?? state.showArabic,
    firstOpenedAt: state.firstOpenedAt,
  );

  Future<void> setLanguage(LearnerLanguage language) async {
    state = _with(language: language);
    await _prefs.setString(_language, language.code);
  }

  Future<void> setJob(Job job) async {
    state = _with(job: job);
    await _prefs.setString(_job, job.name);
  }

  Future<void> setCountry(Country country) async {
    state = _with(country: country);
    await _prefs.setString(_country, country.name);
  }

  Future<void> setReminderMinutes(int minutes) async {
    state = _with(reminderMinutes: minutes);
    await _prefs.setInt(_reminder, minutes);
  }

  Future<void> setShowArabic(bool show) async {
    state = _with(showArabic: show);
    await _prefs.setBool(_showArabic, show);
  }

  Future<void> completeOnboarding() async {
    state = _with(onboardingDone: true);
    await _prefs.setBool(_onboardingDone, true);
  }
}
