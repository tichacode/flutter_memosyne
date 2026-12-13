/// Task dates are local calendar dates stored as 'YYYY-MM-DD' text.
/// (A task on 25 Nov stays on 25 Nov whatever the phone's timezone does.)
String dateKey(DateTime d) {
  final y = d.year.toString().padLeft(4, '0');
  final m = d.month.toString().padLeft(2, '0');
  final day = d.day.toString().padLeft(2, '0');
  return '$y-$m-$day';
}

DateTime parseDateKey(String key) {
  final parts = key.split('-');
  return DateTime(int.parse(parts[0]), int.parse(parts[1]), int.parse(parts[2]));
}

/// Drops the time part (local midnight).
DateTime dateOnly(DateTime d) => DateTime(d.year, d.month, d.day);

/// Calendar-safe day arithmetic (does not break on daylight-saving changes).
DateTime addDays(DateTime d, int days) =>
    DateTime(d.year, d.month, d.day + days);

/// Whole calendar days from [a] to [b] (negative when [b] is earlier).
int daysBetween(DateTime a, DateTime b) => DateTime.utc(b.year, b.month, b.day)
    .difference(DateTime.utc(a.year, a.month, a.day))
    .inDays;
