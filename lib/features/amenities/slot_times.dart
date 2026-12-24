import 'dart:math';
import 'package:intl/date_symbol_data_local.dart';
import 'package:intl/intl.dart';
import '../../core/date_utils.dart';
import '../../l10n/l10n.dart';

/// One key per thing being asked for, so asking twice cannot make two.
String newIdempotencyKey() {
  final random = Random.secure();
  return List.generate(
    16,
    (_) => random.nextInt(256).toRadixString(16).padLeft(2, '0'),
  ).join();
}

/// Slots happen at the hostel, so they are shown in India time whatever the phone is set to.
DateTime indiaClock(DateTime instant) =>
    instant.toUtc().add(const Duration(hours: 5, minutes: 30));

/// The India calendar day of [instant], YYYY-MM-DD.
String indiaDay(DateTime instant) =>
    indiaClock(instant).toIso8601String().substring(0, 10);

/// Weekday and AM/PM names come from intl, in the app's language, as in core/date_utils.
DateFormat _format(String pattern) {
  final code = AppLanguage.instance.value.languageCode;
  if (code == 'en') return DateFormat(pattern, 'en_US');
  initializeDateFormatting();
  return DateFormat(pattern, code);
}

/// "7:30 PM" for a time already read off an India clock.
String formatClock(DateTime time) => _format('h:mm a').format(time);

String clockTime(DateTime instant) => formatClock(indiaClock(instant));

String timeRange(DateTime start, DateTime end) =>
    '${clockTime(start)} – ${clockTime(end)}';

bool _isToday(String day, DateTime now) => day == indiaDay(now);

bool _isTomorrow(String day, DateTime now) =>
    day == indiaDay(now.add(const Duration(days: 1)));

/// Whether [dayLabel] names [day] in words rather than by its weekday and date.
bool isNamedDay(String day, DateTime now) =>
    _isToday(day, now) || _isTomorrow(day, now);

String _weekdayAndDate(String day) =>
    '${weekdayShort(day)} ${DateTime.parse(day).day}';

/// "Today", "Tomorrow", then "Sat 19".
String dayLabel(String day, DateTime now) {
  if (_isToday(day, now)) return activeStrings.commonToday;
  if (_isTomorrow(day, now)) return activeStrings.amenitiesTomorrow;
  return _weekdayAndDate(day);
}

/// "today", "tomorrow" or "Sat 19", to sit inside a sentence.
String dayInWords(String day, DateTime now) {
  if (_isToday(day, now)) return activeStrings.amenitiesDayToday;
  if (_isTomorrow(day, now)) return activeStrings.amenitiesDayTomorrow;
  return _weekdayAndDate(day);
}

String slotWhen(DateTime start, DateTime end) =>
    '${formatDisplayDate(indiaDay(start))}, ${timeRange(start, end)}';

/// "45 min", "2 h 10 min", "3 days".
String durationWords(Duration duration) {
  final l10n = activeStrings;
  final minutes = (duration.inSeconds / 60).ceil();
  if (minutes < 60) return l10n.amenitiesDurationMinutes(minutes);
  if (minutes >= 48 * 60) {
    return l10n.amenitiesDurationDays(minutes ~/ (24 * 60));
  }
  final rest = minutes % 60;
  return rest == 0
      ? l10n.amenitiesDurationHours(minutes ~/ 60)
      : l10n.amenitiesDurationHoursMinutes(minutes ~/ 60, rest);
}

/// "Thu", for a day given as YYYY-MM-DD.
String weekdayShort(String day) => _format('EEE').format(DateTime.parse(day));

enum DayPart { morning, afternoon, evening }

DayPart dayPart(DateTime instant) {
  final hour = indiaClock(instant).hour;
  if (hour < 12) return DayPart.morning;
  return hour < 17 ? DayPart.afternoon : DayPart.evening;
}
