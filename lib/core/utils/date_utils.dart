import 'package:intl/intl.dart';

class AppDateUtils {
  static String formatDate(DateTime date, {String locale = 'en'}) {
    final formatter = DateFormat.yMMMd(locale);
    return formatter.format(date);
  }

  static String formatDateTime(DateTime date, {String locale = 'en'}) {
    final formatter = DateFormat.yMMMd(locale).add_jm();
    return formatter.format(date);
  }

  static String formatShort(DateTime date, {String locale = 'en'}) {
    final formatter = DateFormat.MMMd(locale);
    return formatter.format(date);
  }

  static String formatRelative(DateTime date, {String locale = 'en'}) {
    final now = DateTime.now();
    final difference = now.difference(date);

    if (difference.inDays == 0) return locale == 'ar' ? 'اليوم' : 'Today';
    if (difference.inDays == 1) return locale == 'ar' ? 'أمس' : 'Yesterday';
    if (difference.inDays == -1) return locale == 'ar' ? 'غداً' : 'Tomorrow';
    if (difference.inDays < 7) return '${difference.inDays}d ago';

    return formatDate(date, locale: locale);
  }

  static DateTime startOfDay(DateTime date) {
    return DateTime(date.year, date.month, date.day);
  }

  static DateTime endOfDay(DateTime date) {
    return DateTime(date.year, date.month, date.day, 23, 59, 59);
  }

  static DateTime startOfWeek(DateTime date) {
    final weekday = date.weekday;
    return startOfDay(date.subtract(Duration(days: weekday - 1)));
  }

  static DateTime startOfMonth(DateTime date) {
    return DateTime(date.year, date.month, 1);
  }

  static DateTime endOfMonth(DateTime date) {
    return DateTime(date.year, date.month + 1, 0, 23, 59, 59);
  }

  static bool isSameDay(DateTime a, DateTime b) {
    return a.year == b.year && a.month == b.month && a.day == b.day;
  }
}
// import 'package:intl/intl.dart';

// class AppDateUtils {
//   static String formatDate(DateTime date, {String locale = 'en'}) {
//     final formatter = DateFormat.yMMMd(locale);
//     return formatter.format(date);
//   }

//   static String formatDateTime(DateTime date, {String locale = 'en'}) {
//     final formatter = DateFormat.yMMMd(locale).add_jm();
//     return formatter.format(date);
//   }

//   static String formatShort(DateTime date, {String locale = 'en'}) {
//     final formatter = DateFormat.MMMd(locale);
//     return formatter.format(date);
//   }

//   static String formatRelative(DateTime date, {String locale = 'en'}) {
//     final now = DateTime.now();
//     final difference = now.difference(date);

//     if (difference.inDays == 0) return locale == 'ar' ? 'اليوم' : 'Today';
//     if (difference.inDays == 1) return locale == 'ar' ? 'أمس' : 'Yesterday';
//     if (difference.inDays == -1) return locale == 'ar' ? 'غداً' : 'Tomorrow';
//     if (difference.inDays < 7) return '${difference.inDays}d ago';

//     return formatDate(date, locale: locale);
//   }

//   static DateTime startOfDay(DateTime date) {
//     return DateTime(date.year, date.month, date.day);
//   }

//   static DateTime endOfDay(DateTime date) {
//     return DateTime(date.year, date.month, date.day, 23, 59, 59);
//   }

//   static DateTime startOfWeek(DateTime date) {
//     final weekday = date.weekday;
//     return startOfDay(date.subtract(Duration(days: weekday - 1)));
//   }

//   static DateTime startOfMonth(DateTime date) {
//     return DateTime(date.year, date.month, 1);
//   }

//   static DateTime endOfMonth(DateTime date) {
//     return DateTime(date.year, date.month + 1, 0, 23, 59, 59);
//   }

//   static bool isSameDay(DateTime a, DateTime b) {
//     return a.year == b.year && a.month == b.month && a.day == b.day;
//   }
// }
