import 'package:material_ui/material_ui.dart';

import '../domain/learner.dart';

/// Brand and feedback colours. Each is checked for WCAG AA (4.5:1) against
/// the text colour it is used with (SPEC §12).
abstract final class AppColors {
  static const Color seed = Color(0xFF00695C); // white text 6.5:1
  static const Color background = Color(0xFFFFF8EE);
  static const Color correct = Color(0xFF1B6E3A); // white text 6.2:1
  static const Color correctSoft = Color(0xFFDFF3E4);
  static const Color wrong = Color(0xFFB3261E); // white text 6.5:1
  static const Color wrongSoft = Color(0xFFFBE4E2);
  static const Color streak = Color(0xFFB45309); // white text 5.0:1
}

const String arabicFontFamily = 'Noto Naskh Arabic';

const List<String> _scriptFallback = [
  'Noto Sans Devanagari',
  'Noto Sans Bengali',
  'Noto Nastaliq Urdu',
  arabicFontFamily,
];

/// The UI font for [language]. English uses Roboto, Android's default.
String fontFamilyFor(LearnerLanguage language) => switch (language) {
  LearnerLanguage.ur => 'Noto Nastaliq Urdu',
  LearnerLanguage.hi => 'Noto Sans Devanagari',
  LearnerLanguage.bn => 'Noto Sans Bengali',
  LearnerLanguage.en => 'Roboto',
};

ThemeData buildTheme(LearnerLanguage language) {
  final scheme = ColorScheme.fromSeed(
    seedColor: AppColors.seed,
    surface: AppColors.background,
  );
  final base = ThemeData(
    colorScheme: scheme,
    scaffoldBackgroundColor: AppColors.background,
    fontFamily: fontFamilyFor(language),
    fontFamilyFallback: _scriptFallback,
    // Every control keeps the 48 dp minimum tap target (SPEC §12).
    materialTapTargetSize: MaterialTapTargetSize.padded,
    visualDensity: VisualDensity.standard,
  );
  final textTheme = language == LearnerLanguage.ur
      ? _withNaturalLineHeight(base.textTheme)
      : base.textTheme;
  final buttonText = textTheme.titleMedium?.copyWith(fontSize: 18);
  const buttonSize = Size(64, 56);
  final buttonShape = RoundedRectangleBorder(
    borderRadius: BorderRadius.circular(16),
  );
  return base.copyWith(
    textTheme: textTheme,
    appBarTheme: AppBarTheme(
      // Nastaliq titles need more than the default 56 dp.
      toolbarHeight: language == LearnerLanguage.ur ? 72 : null,
      backgroundColor: AppColors.background,
      surfaceTintColor: Colors.transparent,
      centerTitle: true,
    ),
    cardTheme: CardThemeData(
      color: Colors.white,
      elevation: 0,
      margin: EdgeInsets.zero,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(20),
        side: BorderSide(color: scheme.outlineVariant),
      ),
    ),
    filledButtonTheme: FilledButtonThemeData(
      style: FilledButton.styleFrom(
        minimumSize: buttonSize,
        shape: buttonShape,
        textStyle: buttonText,
      ),
    ),
    outlinedButtonTheme: OutlinedButtonThemeData(
      style: OutlinedButton.styleFrom(
        minimumSize: buttonSize,
        shape: buttonShape,
        textStyle: buttonText,
      ),
    ),
  );
}

/// Material's type scale pins a line height on every style (it is merged in
/// by `Theme.of`, per script). Nastaliq slopes and stacks far beyond that
/// box, so lines collide; [kTextHeightNone] restores the font's own metrics,
/// which leave the room the script needs.
TextTheme _withNaturalLineHeight(TextTheme theme) {
  TextStyle? natural(TextStyle? style) =>
      (style ?? const TextStyle()).copyWith(height: kTextHeightNone);
  return theme.copyWith(
    displayLarge: natural(theme.displayLarge),
    displayMedium: natural(theme.displayMedium),
    displaySmall: natural(theme.displaySmall),
    headlineLarge: natural(theme.headlineLarge),
    headlineMedium: natural(theme.headlineMedium),
    headlineSmall: natural(theme.headlineSmall),
    titleLarge: natural(theme.titleLarge),
    titleMedium: natural(theme.titleMedium),
    titleSmall: natural(theme.titleSmall),
    bodyLarge: natural(theme.bodyLarge),
    bodyMedium: natural(theme.bodyMedium),
    bodySmall: natural(theme.bodySmall),
    labelLarge: natural(theme.labelLarge),
    labelMedium: natural(theme.labelMedium),
    labelSmall: natural(theme.labelSmall),
  );
}
