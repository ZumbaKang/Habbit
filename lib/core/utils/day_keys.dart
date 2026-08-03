import 'package:intl/intl.dart';

final _dayFormat = DateFormat('yyyy-MM-dd');

String dayKeyFor(DateTime date) => _dayFormat.format(DateTime(date.year, date.month, date.day));

DateTime dateFromDayKey(String dayKey) {
  final parts = dayKey.split('-');
  return DateTime(
    int.parse(parts[0]),
    int.parse(parts[1]),
    int.parse(parts[2]),
  );
}

List<String> previousDayKeys(DateTime from, int count) {
  final keys = <String>[];
  var cursor = DateTime(from.year, from.month, from.day);
  for (var i = 0; i < count; i++) {
    keys.add(dayKeyFor(cursor));
    cursor = cursor.subtract(const Duration(days: 1));
  }
  return keys;
}
