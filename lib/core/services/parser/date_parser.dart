import '../../utils/app_logger.dart';

class DateParser {
  DateParser._();

  static final Map<String, int> _relativeDays = {
    'today': 0,
    'yesterday': -1,
    'tomorrow': 1,
    'النهاردة': 0,
    'النهارده': 0,
    'اليوم': 0,
    'امبارح': -1,
    'أمس': -1,
    'البارحة': -1,
    'بكرة': 1,
    'غدا': 1,
    'غداً': 1,
  };

  static final Map<String, int> _relativeWeeks = {
    'last week': -7,
    'this week': 0,
    'next week': 7,
    'الأسبوع الماضي': -7,
    'هذا الأسبوع': 0,
    'الأسبوع القادم': 7,
  };

  static final Map<String, int> _relativeMonths = {
    'last month': -1,
    'this month': 0,
    'next month': 1,
    'الشهر الماضي': -1,
    'هذا الشهر': 0,
    'الشهر القادم': 1,
  };

  static final Map<String, int> _weekDays = {
    'monday': DateTime.monday,
    'tuesday': DateTime.tuesday,
    'wednesday': DateTime.wednesday,
    'thursday': DateTime.thursday,
    'friday': DateTime.friday,
    'saturday': DateTime.saturday,
    'sunday': DateTime.sunday,
    'الاثنين': DateTime.monday,
    'الثلاثاء': DateTime.tuesday,
    'الأربعاء': DateTime.wednesday,
    'الخميس': DateTime.thursday,
    'الجمعة': DateTime.friday,
    'السبت': DateTime.saturday,
    'الأحد': DateTime.sunday,
  };

  static final Map<String, int> _dayParts = {
    'this morning': 0,
    'this afternoon': 0,
    'this evening': 0,
    'tonight': 0,
    'last night': -1,
    'الصباح': 0,
    'المساء': 0,
    'الليل': 0,
  };

  static DateTime? parse(String text) {
    final now = DateTime.now();
    final lowerText = text.toLowerCase();

    for (final entry in _relativeDays.entries) {
      if (lowerText.contains(entry.key.toLowerCase())) {
        AppLogger.i(
            'Date parsed: ${entry.key} -> ${now.add(Duration(days: entry.value))}');
        return now.add(Duration(days: entry.value));
      }
    }

    for (final entry in _relativeWeeks.entries) {
      if (lowerText.contains(entry.key.toLowerCase())) {
        return now.add(Duration(days: entry.value));
      }
    }

    for (final entry in _relativeMonths.entries) {
      if (lowerText.contains(entry.key.toLowerCase())) {
        return DateTime(now.year, now.month + entry.value, now.day);
      }
    }

    for (final entry in _dayParts.entries) {
      if (lowerText.contains(entry.key.toLowerCase())) {
        return now.add(Duration(days: entry.value));
      }
    }

    for (final entry in _weekDays.entries) {
      if (lowerText.contains(entry.key.toLowerCase())) {
        final targetWeekday = entry.value;
        final currentWeekday = now.weekday;
        int daysDifference = targetWeekday - currentWeekday;
        if (daysDifference > 0) daysDifference -= 7;
        return now.add(Duration(days: daysDifference));
      }
    }

    AppLogger.d('No date found in text, defaulting to today');
    return now;
  }
}
