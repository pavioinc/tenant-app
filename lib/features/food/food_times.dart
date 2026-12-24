import 'package:material_ui/material_ui.dart';
import '../../core/date_utils.dart';
import '../../theme/pavio_spacing.dart';
import '../amenities/slot_times.dart';

export '../amenities/slot_times.dart'
    show clockTime, dayLabel, indiaDay, newIdempotencyKey;

/// "7:30 PM" for the server's "19:30".
String mealTime(String hhmm) {
  final hour = int.parse(hhmm.substring(0, 2));
  final twelve = hour % 12 == 0 ? 12 : hour % 12;
  return '$twelve:${hhmm.substring(3, 5)} ${hour < 12 ? 'AM' : 'PM'}';
}

/// "today", "tomorrow" or "Sat 19", to sit inside a sentence.
String dayInWords(String day, DateTime now) {
  final label = dayLabel(day, now);
  return label == 'Today' || label == 'Tomorrow' ? label.toLowerCase() : label;
}

/// "9:00 PM today".
String cutoffWords(DateTime cutoff, DateTime now) =>
    '${clockTime(cutoff)} ${dayInWords(indiaDay(cutoff), now)}';

/// "24 Dec to 28 Dec 2026", or the one day. The year is said twice only when it changes.
String dayRange(String from, String to) {
  final end = formatDisplayDate(to);
  if (from == to) return end;
  var start = formatDisplayDate(from);
  if (from.substring(0, 4) == to.substring(0, 4)) {
    start = start.substring(0, start.lastIndexOf(' '));
  }
  return '$start to $end';
}

/// "Breakfast, Lunch and Dinner".
String listWords(List<String> words) => words.length < 2
    ? words.join()
    : '${words.sublist(0, words.length - 1).join(', ')} and ${words.last}';

/// Lines a text button's words up with the text above it.
final flushButton = TextButton.styleFrom(
  padding: const EdgeInsets.only(right: PavioSpacing.s16),
);
