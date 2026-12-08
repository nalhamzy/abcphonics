import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:yallakhaleeji/app.dart';
import 'package:yallakhaleeji/data/audio.dart';
import 'package:yallakhaleeji/data/db/app_database.dart';
import 'package:yallakhaleeji/data/providers.dart';
import 'package:yallakhaleeji/data/settings.dart';
import 'package:yallakhaleeji/domain/day.dart';

import 'support/harness.dart';

/// A small, cheap phone: 360 x 780 dp.
void usePhoneScreen(WidgetTester tester) {
  tester.view.physicalSize = const Size(1080, 2340);
  tester.view.devicePixelRatio = 3;
  addTearDown(tester.view.reset);
}

const onboarded = <String, Object>{
  'language': 'en',
  'job': 'other',
  'country': 'om',
  'onboarding_done': true,
};

void main() {
  late AppDatabase db;
  final now = DateTime(2027, 5, 3, 21);

  Future<void> pumpApp(
    WidgetTester tester, {
    Map<String, Object> prefs = const {},
  }) async {
    usePhoneScreen(tester);
    SharedPreferences.setMockInitialValues(prefs);
    final preferences = await SharedPreferences.getInstance();
    await tester.pumpWidget(
      ProviderScope(
        // A new scope each time, as after a process restart.
        key: UniqueKey(),
        overrides: [
          sharedPreferencesProvider.overrideWithValue(preferences),
          databaseProvider.overrideWithValue(db),
          phraseAudioProvider.overrideWithValue(FakePhraseAudio()),
          clockProvider.overrideWithValue(() => now),
        ],
        child: const YallaApp(),
      ),
    );
    await tester.pumpAndSettle();
  }

  Future<void> tap(WidgetTester tester, Finder finder) async {
    await tester.ensureVisible(finder);
    await tester.tap(finder);
    await tester.pumpAndSettle();
  }

  Finder button(String label) => find.ancestor(
    of: find.text(label),
    matching: find.bySubtype<ButtonStyleButton>(),
  );

  Finder tab(String label) => find.descendant(
    of: find.byType(NavigationBar),
    matching: find.text(label),
  );

  TextDirection directionOf(WidgetTester tester) =>
      Directionality.of(tester.element(find.byType(Scaffold).first));

  setUp(() async => db = await seededDatabase());
  tearDown(() => db.close());

  testWidgets('onboarding, first lesson and streak, in Bangla', (tester) async {
    await pumpApp(tester);

    // Language: the interface switches the moment a card is tapped.
    expect(find.text('Choose your language'), findsOneWidget);
    await tap(tester, find.text('اردو'));
    expect(find.text('اپنی زبان چنیں'), findsOneWidget);
    expect(directionOf(tester), TextDirection.rtl);
    await tap(tester, find.text('বাংলা'));
    expect(find.text('আপনার ভাষা বেছে নিন'), findsOneWidget);
    expect(directionOf(tester), TextDirection.ltr);
    await tap(tester, button('এগিয়ে যান'));

    // Job and country: Continue stays disabled until something is chosen.
    expect(find.text('আপনার কাজ কী?'), findsOneWidget);
    expect(
      tester.widget<ButtonStyleButton>(button('এগিয়ে যান')).enabled,
      isFalse,
    );
    await tap(tester, find.text('অন্যান্য'));
    await tap(tester, button('এগিয়ে যান'));
    await tap(tester, find.text('ওমান'));
    await tap(tester, button('এগিয়ে যান'));

    // First phrase: pronunciation in Bangla script, no Arabic by default.
    expect(find.text('আসসালামু আলাইকুম'), findsOneWidget);
    expect(find.text('السلام عليكم'), findsNothing);
    await tap(tester, button('আমি বলেছি'));
    await tap(tester, button('এগিয়ে যান'));

    // Reminder: defaults to 21:00, then Home.
    expect(find.text('মনে করানোর সময়'), findsOneWidget);
    await tap(tester, button('এগিয়ে যান'));
    expect(find.text('আজকের পাঠ'), findsOneWidget);
    expect(find.text('সালাম ও কুশল'), findsOneWidget);
    expect(find.text('আজ থেকে আপনার ধারা শুরু করুন'), findsOneWidget);

    // The lesson: 8 steps covering all 7 exercise types.
    await tap(tester, button('শুরু করুন'));
    expect(
      find.text('সকালে আপনার সুপারভাইজারের সাথে দেখা হলো।'),
      findsOneWidget,
    );
    await tap(tester, button('এগিয়ে যান')); // listen_intro

    expect(find.text('এর মানে কী?'), findsOneWidget);
    await tap(tester, find.text('আপনি কেমন আছেন? (পুরুষকে)'));
    expect(find.text('সঠিক'), findsOneWidget);
    await tap(tester, button('এগিয়ে যান')); // listen_choose_meaning, right

    await tap(tester, button('আমি বলেছি')); // speak

    expect(find.text('উত্তর বেছে নিন'), findsOneWidget);
    await tap(tester, find.text('শুকরান'));
    expect(find.text('ঠিক হয়নি'), findsOneWidget);
    await tap(tester, button('এগিয়ে যান')); // listen_choose_reply, wrong

    expect(find.text('শব্দগুলো ঠিক ক্রমে সাজান'), findsOneWidget);
    for (final word in ['ওয়া', 'আলাইকুম', 'আসসালাম']) {
      await tap(tester, find.widgetWithText(ActionChip, word));
    }
    await tap(tester, button('যাচাই করুন'));
    expect(find.text('সঠিক'), findsOneWidget);
    await tap(tester, button('এগিয়ে যান')); // build_phrase, right

    expect(find.text('জেনে রাখা ভালো'), findsOneWidget);
    await tap(tester, button('এগিয়ে যান')); // culture_tip
    await tap(tester, button('আমি বলেছি')); // speak

    expect(find.text('এবার আপনার পালা'), findsOneWidget);
    await tap(tester, button('এগিয়ে যান')); // roleplay: other
    await tap(tester, button('আমি বলেছি')); // you
    await tap(tester, button('এগিয়ে যান')); // other
    await tap(tester, button('আমি বলেছি')); // you

    expect(find.text('পাঠ শেষ'), findsOneWidget);
    expect(find.text('1 দিনের ধারা'), findsOneWidget);
    await tap(tester, button('হয়ে গেছে'));

    // Back on Home: goal met, nothing left in the seed content.
    expect(find.text('1 দিনের ধারা'), findsOneWidget);
    expect(find.text('আজকের লক্ষ্য পূরণ হয়েছে'), findsOneWidget);
    expect(find.text('আপনি সব পাঠ শেষ করেছেন। শাবাশ!'), findsOneWidget);

    // Saved locally: progress, the review for the one mistake, sync events.
    expect((await db.listLessons('survival', 'bn')).single.completed, isTrue);
    final review = await db.select(db.reviewItems).getSingle();
    expect(
      (review.phraseId, review.dueDay),
      ('ph_0002', Day.of(now).plus(1).epochDay),
    );
    final events = await db.unsyncedEvents();
    expect(events.map((e) => e.type), [
      'step_answered',
      'step_answered',
      'step_answered',
      'lesson_completed',
    ]);
  });

  testWidgets('a lesson resumes at the same step after a restart', (
    tester,
  ) async {
    await pumpApp(tester, prefs: onboarded);
    await tap(tester, button('Start'));
    await tap(tester, button('Continue')); // listen_intro done
    expect(find.text('What does it mean?'), findsOneWidget);
    await tap(tester, find.text('Thank you')); // wrong
    await tap(tester, button('Continue'));
    expect(find.text('Say it out loud'), findsOneWidget);

    // Kill the app (new widget tree and provider scope), same database.
    await pumpApp(tester, prefs: onboarded);
    expect(find.text("Today's lesson"), findsOneWidget);
    await tap(tester, button('Start'));
    expect(find.text('Say it out loud'), findsOneWidget);
    expect((await db.lessonSession('sv_01'))!.mistakes, {'ph_0003'});
  });

  testWidgets('leaving a lesson asks first', (tester) async {
    await pumpApp(tester, prefs: onboarded);
    await tap(tester, button('Start'));
    await tap(tester, find.byTooltip('Close lesson'));
    expect(find.text('Leave this lesson?'), findsOneWidget);
    await tap(tester, button('Keep going'));
    expect(find.text('Listen'), findsOneWidget);
    await tap(tester, find.byTooltip('Close lesson'));
    await tap(tester, button('Leave'));
    expect(find.text("Today's lesson"), findsOneWidget);
  });

  testWidgets('build_phrase gives two tries, then shows the answer', (
    tester,
  ) async {
    await db.saveLessonSession('sv_01', 4, const {});
    await pumpApp(tester, prefs: onboarded);
    await tap(tester, button('Start'));
    expect(find.text('Put the words in order'), findsOneWidget);

    Future<void> buildWrong() async {
      for (final word in ['as-salaam', 'alaykum', 'wa']) {
        await tap(tester, find.widgetWithText(ActionChip, word));
      }
      await tap(tester, button('Check'));
    }

    expect(tester.widget<ButtonStyleButton>(button('Check')).enabled, isFalse);
    await buildWrong();
    expect(find.text('Not quite'), findsOneWidget);
    expect(find.textContaining('wa alaykum as-salaam'), findsNothing);
    await tap(tester, button('Try again'));
    await buildWrong();
    expect(find.textContaining('wa alaykum as-salaam'), findsOneWidget);
    await tap(tester, button('Continue'));
    expect((await db.lessonSession('sv_01'))!.mistakes, {'ph_0002'});
  });

  testWidgets('changing the language in Profile re-renders in place', (
    tester,
  ) async {
    await pumpApp(tester, prefs: onboarded);
    await tap(tester, tab('Profile'));
    await tap(tester, find.text('Language'));
    await tap(tester, find.text('اردو'));

    expect(directionOf(tester), TextDirection.rtl);
    expect(find.text('پروفائل'), findsWidgets);
    expect(find.text('Profile'), findsNothing);

    // Content follows: Learn shows the track and lesson in Urdu.
    await tap(tester, tab('سیکھیں'));
    expect(find.text('بنیادی جملے'), findsOneWidget);
    expect(find.text('سلام دعا'), findsOneWidget);

    // The Arabic-script toggle is off by default and applies everywhere.
    await tap(tester, tab('جملے'));
    expect(find.text('السلام عليكم'), findsNothing);
    await tap(tester, tab('پروفائل'));
    await tap(tester, find.text('عربی لکھائی دکھائیں'));
    await tap(tester, tab('جملے'));
    expect(find.text('السلام عليكم'), findsOneWidget);
  });

  testWidgets('phrasebook search matches meaning and Latin pronunciation', (
    tester,
  ) async {
    await pumpApp(tester, prefs: {...onboarded, 'language': 'hi'});
    await tap(tester, tab('वाक्य'));
    expect(find.text('विनम्र वाक्य'), findsOneWidget);

    await tester.enterText(find.byType(TextField), 'shukran');
    await tester.pumpAndSettle();
    expect(find.text('शुक्रन'), findsOneWidget);
    expect(find.text('अस्सलामु अलैकुम'), findsNothing);

    await tester.enterText(find.byType(TextField), 'कैसे');
    await tester.pumpAndSettle();
    expect(find.text('श्लोनक?'), findsOneWidget);

    await tester.enterText(find.byType(TextField), 'zzz');
    await tester.pumpAndSettle();
    expect(find.text('कोई वाक्य नहीं मिला'), findsOneWidget);
  });

  testWidgets('layouts hold at 130% font size on a small phone', (
    tester,
  ) async {
    tester.platformDispatcher.textScaleFactorTestValue = 1.3;
    addTearDown(tester.platformDispatcher.clearTextScaleFactorTestValue);
    await pumpApp(tester, prefs: {...onboarded, 'language': 'bn'});
    for (final label in ['শিখুন', 'বলুন', 'বাক্য', 'প্রোফাইল', 'হোম']) {
      await tap(tester, tab(label));
    }
    await tap(tester, button('শুরু করুন'));
    for (var i = 0; i < 2; i++) {
      await tap(tester, button('এগিয়ে যান').first);
    }
    // Any RenderFlex overflow would have failed the test by now.
    expect(tester.takeException(), isNull);
  });
}
