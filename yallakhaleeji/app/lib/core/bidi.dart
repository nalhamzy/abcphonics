/// Unicode bidi isolation (SPEC §12): an Arabic phrase placed inside a
/// Bangla, Hindi or English sentence must not reorder the text around it.
library;

const String _rli = '\u2067'; // right-to-left isolate
const String _fsi = '\u2068'; // first-strong isolate
const String _pdi = '\u2069'; // pop directional isolate

/// Wraps Arabic-script text so it renders right-to-left as one unit.
String isolateArabic(String text) => '$_rli$text$_pdi';

/// Wraps text of unknown direction (e.g. a learner's saved phrase).
String isolate(String text) => '$_fsi$text$_pdi';
