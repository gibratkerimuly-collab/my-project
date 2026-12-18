import 'package:flutter/widgets.dart';
import 'app_strings.dart';

/// English is the default; Russian and Kazakh (Cyrillic) are fully supported.
const kLocales = [Locale('en'), Locale('ru'), Locale('kk')];
const kLanguageNames = ['English', 'Русский', 'Қазақша'];
const kLanguageCodes = ['EN', 'RU', 'KK'];

int langIndexOf(BuildContext c) {
  switch (Localizations.localeOf(c).languageCode) {
    case 'ru':
      return 1;
    case 'kk':
      return 2;
    default:
      return 0;
  }
}

/// A piece of content translated into all three app languages.
/// Used for demo data (destinations, tours, cruises…) so that one screen
/// never mixes languages.
class LText {
  final String en;
  final String ru;
  final String kk;
  const LText(this.en, this.ru, this.kk);
  const LText.all(String s)
      : en = s,
        ru = s,
        kk = s;

  String byIndex(int i) => i == 1 ? ru : (i == 2 ? kk : en);
  String of(BuildContext c) => byIndex(langIndexOf(c));
}

extension L10nX on BuildContext {
  /// Translate a UI key from [kStrings]. Falls back to English, then the key.
  String t(String key) {
    final v = kStrings[key];
    if (v == null) return key;
    final i = langIndexOf(this);
    return v.length > i ? v[i] : v[0];
  }

  /// Translate with `{placeholders}`.
  String tp(String key, Map<String, Object> params) {
    var s = t(key);
    params.forEach((k, v) => s = s.replaceAll('{$k}', '$v'));
    return s;
  }

  /// "3 nights" / "3 ночи" / "3 түн"
  String plural(int n, String unit) => '$n ${pluralWord(n, unit)}';

  String pluralWord(int n, String unit) {
    final forms = _plurals[unit];
    if (forms == null) return unit;
    final i = langIndexOf(this);
    final f = forms[i];
    if (i == 1) {
      final m10 = n % 10, m100 = n % 100;
      if (m10 == 1 && m100 != 11) return f[0];
      if (m10 >= 2 && m10 <= 4 && (m100 < 12 || m100 > 14)) return f[1];
      return f[2];
    }
    if (i == 2) return f[0]; // Kazakh nouns stay singular after numerals
    return n == 1 ? f[0] : f[1];
  }
}

const Map<String, List<List<String>>> _plurals = {
  'night': [
    ['night', 'nights'],
    ['ночь', 'ночи', 'ночей'],
    ['түн']
  ],
  'day': [
    ['day', 'days'],
    ['день', 'дня', 'дней'],
    ['күн']
  ],
  'traveler': [
    ['traveler', 'travelers'],
    ['путешественник', 'путешественника', 'путешественников'],
    ['саяхатшы']
  ],
  'guest': [
    ['guest', 'guests'],
    ['гость', 'гостя', 'гостей'],
    ['қонақ']
  ],
  'adult': [
    ['adult', 'adults'],
    ['взрослый', 'взрослых', 'взрослых'],
    ['ересек']
  ],
  'child': [
    ['child', 'children'],
    ['ребёнок', 'ребёнка', 'детей'],
    ['бала']
  ],
  'room': [
    ['room', 'rooms'],
    ['номер', 'номера', 'номеров'],
    ['бөлме']
  ],
  'seat': [
    ['seat left', 'seats left'],
    ['место', 'места', 'мест'],
    ['орын қалды']
  ],
  'review': [
    ['review', 'reviews'],
    ['отзыв', 'отзыва', 'отзывов'],
    ['пікір']
  ],
  'stop': [
    ['stop', 'stops'],
    ['пересадка', 'пересадки', 'пересадок'],
    ['ауысым']
  ],
  'stay': [
    ['stay', 'stays'],
    ['проживание', 'проживания', 'проживаний'],
    ['тұрақ']
  ],
};

// ---------------------------------------------------------------------------
// Dates
// ---------------------------------------------------------------------------
const _monthsShort = [
  ['Jan', 'Feb', 'Mar', 'Apr', 'May', 'Jun', 'Jul', 'Aug', 'Sep', 'Oct', 'Nov', 'Dec'],
  ['января', 'февраля', 'марта', 'апреля', 'мая', 'июня', 'июля', 'августа', 'сентября', 'октября', 'ноября', 'декабря'],
  ['қаңтар', 'ақпан', 'наурыз', 'сәуір', 'мамыр', 'маусым', 'шілде', 'тамыз', 'қыркүйек', 'қазан', 'қараша', 'желтоқсан'],
];
const _monthsNominative = [
  ['January', 'February', 'March', 'April', 'May', 'June', 'July', 'August', 'September', 'October', 'November', 'December'],
  ['Январь', 'Февраль', 'Март', 'Апрель', 'Май', 'Июнь', 'Июль', 'Август', 'Сентябрь', 'Октябрь', 'Ноябрь', 'Декабрь'],
  ['Қаңтар', 'Ақпан', 'Наурыз', 'Сәуір', 'Мамыр', 'Маусым', 'Шілде', 'Тамыз', 'Қыркүйек', 'Қазан', 'Қараша', 'Желтоқсан'],
];
const _monthTags = [
  ['JAN', 'FEB', 'MAR', 'APR', 'MAY', 'JUN', 'JUL', 'AUG', 'SEP', 'OCT', 'NOV', 'DEC'],
  ['ЯНВ', 'ФЕВ', 'МАР', 'АПР', 'МАЙ', 'ИЮН', 'ИЮЛ', 'АВГ', 'СЕН', 'ОКТ', 'НОЯ', 'ДЕК'],
  ['ҚАҢ', 'АҚП', 'НАУ', 'СӘУ', 'МАМ', 'МАУ', 'ШІЛ', 'ТАМ', 'ҚЫР', 'ҚАЗ', 'ҚАР', 'ЖЕЛ'],
];
const _weekdayInitials = [
  ['S', 'M', 'T', 'W', 'T', 'F', 'S'],
  ['В', 'П', 'В', 'С', 'Ч', 'П', 'С'],
  ['Ж', 'Д', 'С', 'С', 'Б', 'Ж', 'С'],
];

String fmtDate(BuildContext c, DateTime d) =>
    '${d.day} ${_monthsShort[langIndexOf(c)][d.month - 1]} ${d.year}';

String fmtDayMonth(BuildContext c, DateTime d) =>
    '${d.day} ${_monthsShort[langIndexOf(c)][d.month - 1]}';

/// "16–19 May 2027" · "27 Mar–5 Apr 2027"
String fmtRange(BuildContext c, DateTime a, DateTime b) {
  final m = _monthsShort[langIndexOf(c)];
  if (a.year == b.year && a.month == b.month) {
    return '${a.day}–${b.day} ${m[a.month - 1]} ${a.year}';
  }
  if (a.year == b.year) {
    return '${a.day} ${m[a.month - 1]}–${b.day} ${m[b.month - 1]} ${b.year}';
  }
  return '${fmtDate(c, a)}–${fmtDate(c, b)}';
}

String monthYear(BuildContext c, DateTime d) =>
    '${_monthsNominative[langIndexOf(c)][d.month - 1]} ${d.year}';

String monthTag(BuildContext c, int month) => _monthTags[langIndexOf(c)][month - 1];

List<String> weekdayInitials(BuildContext c) => _weekdayInitials[langIndexOf(c)];

/// Uppercase helper that is safe for Kazakh / Russian Cyrillic.
String upper(String s) => s.toUpperCase();
