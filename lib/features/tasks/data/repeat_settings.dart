import 'package:intl/intl.dart';
import 'package:memosyne/core/utils/date_keys.dart';
import 'package:rrule/rrule.dart';

/// Weekday number (1 = Monday .. 7 = Sunday) -> short local name.
String weekdayName(String locale, int weekday) =>
    DateFormat.E(locale).format(DateTime(2024, 1, weekday)); // 1 Jan 2024 = Monday

enum RepeatFrequency { daily, weekly, monthly, yearly }

enum RepeatEnd { never, onDate, afterCount }

/// Which occurrences an edit or a delete applies to.
enum RepeatScope { thisOnly, thisAndFollowing, all }

/// What the "Repeat" popup edits. Stored in the database as an RRULE text
/// (tasks.recurrence_rule), built by [toRuleString] and read back by
/// [fromRuleString].
class RepeatSettings {
  const RepeatSettings({
    required this.frequency,
    this.interval = 1,
    this.weekdays = const {},
    this.monthlyLastDay = false,
    this.endType = RepeatEnd.never,
    this.until,
    this.count,
  });

  final RepeatFrequency frequency;

  /// "Every [interval] day / week / month / year". At least 1.
  final int interval;

  /// Weekly only: DateTime.monday .. DateTime.sunday (1..7).
  final Set<int> weekdays;

  /// Monthly only: true = last day of the month, false = the start date's day.
  final bool monthlyLastDay;

  final RepeatEnd endType;

  /// Date-only. Used when [endType] is [RepeatEnd.onDate].
  final DateTime? until;

  /// Used when [endType] is [RepeatEnd.afterCount].
  final int? count;

  /// Same rule, but ending on [lastDay] (an "until" date, no count).
  RepeatSettings withEndOn(DateTime lastDay) => RepeatSettings(
        frequency: frequency,
        interval: interval,
        weekdays: weekdays,
        monthlyLastDay: monthlyLastDay,
        endType: RepeatEnd.onDate,
        until: dateOnly(lastDay),
      );

  /// Same rule with another number of repeats.
  RepeatSettings withCount(int newCount) => RepeatSettings(
        frequency: frequency,
        interval: interval,
        weekdays: weekdays,
        monthlyLastDay: monthlyLastDay,
        endType: RepeatEnd.afterCount,
        count: newCount,
      );

  /// The rule moved [delta] days later (or earlier): weekly weekdays and an
  RepeatSettings shiftedByDays(int delta) {
    if (delta == 0) return this;
    var days = weekdays;
    if (frequency == RepeatFrequency.weekly && weekdays.isNotEmpty) {
      days = {for (final d in weekdays) (d - 1 + delta) % 7 + 1};
    }
    final end = until;
    return RepeatSettings(
      frequency: frequency,
      interval: interval,
      weekdays: days,
      monthlyLastDay: monthlyLastDay,
      endType: endType,
      until: end, // == null ? null : addDays(end, delta),   /// "until" date move with it. Used when a series is shifted to other dates.
      count: count,
    );
  }

  /// True when [other] describes the same repeat pattern.
  bool sameAs(RepeatSettings? other) {
    if (other == null) return false;
    final a = until;
    final b = other.until;
    final sameUntil = (a == null && b == null) ||
        (a != null && b != null && dateKey(a) == dateKey(b));
    return frequency == other.frequency &&
        interval == other.interval &&
        weekdays.length == other.weekdays.length &&
        weekdays.containsAll(other.weekdays) &&
        monthlyLastDay == other.monthlyLastDay &&
        endType == other.endType &&
        sameUntil &&
        count == other.count;
  }

  /// RRULE text, e.g. 'RRULE:FREQ=WEEKLY;BYDAY=MO,WE'.
  /// [start] is the task's date (the series starts there).
  String toRuleString(DateTime start) {
    final Frequency freq;
    switch (frequency) {
      case RepeatFrequency.daily:
        freq = Frequency.daily;
      case RepeatFrequency.weekly:
        freq = Frequency.weekly;
      case RepeatFrequency.monthly:
        freq = Frequency.monthly;
      case RepeatFrequency.yearly:
        freq = Frequency.yearly;
    }

    final days = weekdays.isEmpty ? {start.weekday} : weekdays;
    final end = until;

    final rule = RecurrenceRule(
      frequency: freq,
      interval: interval,
      byWeekDays: frequency == RepeatFrequency.weekly
          ? [for (final day in days) ByWeekDayEntry(day)]
          : const <ByWeekDayEntry>[],
      byMonthDays: frequency == RepeatFrequency.monthly
          ? [monthlyLastDay ? -1 : start.day]
          : const <int>[],
      until: (endType == RepeatEnd.onDate && end != null)
          ? DateTime.utc(end.year, end.month, end.day)
          : null,
      count: endType == RepeatEnd.afterCount ? (count ?? 1) : null,
    );
    return rule.toString();
  }

  /// Reads a rule written by [toRuleString]. Returns null if it can't be read.
  static RepeatSettings? fromRuleString(String text) {
    try {
      final rule = RecurrenceRule.fromString(text);

      final RepeatFrequency frequency;
      switch (rule.frequency) {
        case Frequency.daily:
          frequency = RepeatFrequency.daily;
        case Frequency.weekly:
          frequency = RepeatFrequency.weekly;
        case Frequency.monthly:
          frequency = RepeatFrequency.monthly;
        case Frequency.yearly:
          frequency = RepeatFrequency.yearly;
        default:
          return null;
      }

      final until = rule.until;
      final count = rule.count;
      return RepeatSettings(
        frequency: frequency,
        interval: rule.interval ?? 1,
        weekdays: rule.byWeekDays.map((entry) => entry.day).toSet(),
        monthlyLastDay: rule.byMonthDays.contains(-1),
        endType: until != null
            ? RepeatEnd.onDate
            : (count != null ? RepeatEnd.afterCount : RepeatEnd.never),
        until: until == null
            ? null
            : DateTime(until.year, until.month, until.day),
        count: count,
      );
    } catch (_) {
      return null;
    }
  }
}
