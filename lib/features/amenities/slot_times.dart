import 'dart:math';
import '../../core/date_utils.dart';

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

String clockTime(DateTime instant) {
  final time = indiaClock(instant);
  final hour = time.hour % 12 == 0 ? 12 : time.hour % 12;
  final minute = time.minute.toString().padLeft(2, '0');
  return '$hour:$minute ${time.hour < 12 ? 'AM' : 'PM'}';
}

String timeRange(DateTime start, DateTime end) =>
    '${clockTime(start)} – ${clockTime(end)}';

const _shortWeekdays = ['Mon', 'Tue', 'Wed', 'Thu', 'Fri', 'Sat', 'Sun'];

/// "Today", "Tomorrow", then "Sat 19".
String dayLabel(String day, DateTime now) {
  if (day == indiaDay(now)) return 'Today';
  if (day == indiaDay(now.add(const Duration(days: 1)))) return 'Tomorrow';
  final date = DateTime.parse(day);
  return '${_shortWeekdays[date.weekday - 1]} ${date.day}';
}

String slotWhen(DateTime start, DateTime end) =>
    '${formatDisplayDate(indiaDay(start))}, ${timeRange(start, end)}';

/// "45 min", "2 h 10 min", "3 days".
String durationWords(Duration duration) {
  final minutes = (duration.inSeconds / 60).ceil();
  if (minutes < 60) return '$minutes min';
  if (minutes >= 48 * 60) return '${minutes ~/ (24 * 60)} days';
  final rest = minutes % 60;
  return '${minutes ~/ 60} h${rest == 0 ? '' : ' $rest min'}';
}

/// "Thu", for a day given as YYYY-MM-DD.
String weekdayShort(String day) =>
    _shortWeekdays[DateTime.parse(day).weekday - 1];

enum DayPart { morning, afternoon, evening }

DayPart dayPart(DateTime instant) {
  final hour = indiaClock(instant).hour;
  if (hour < 12) return DayPart.morning;
  return hour < 17 ? DayPart.afternoon : DayPart.evening;
}
