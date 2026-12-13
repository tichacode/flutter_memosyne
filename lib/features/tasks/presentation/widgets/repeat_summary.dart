import 'package:intl/intl.dart';
import 'package:memosyne/features/tasks/data/repeat_settings.dart';
import 'package:memosyne/l10n/app_localizations.dart';

/// Weekday number (1 = Monday .. 7 = Sunday) -> short local name.
String weekdayName(String locale, int weekday) =>
    DateFormat.E(locale).format(DateTime(2024, 1, weekday)); // 1 Jan 2024 = Monday

/// Human text such as "Every 2 weeks, on Mon, Wed, until 31 Dec 2027".
String describeRepeat(
  AppLocalizations l10n,
  String locale,
  RepeatSettings settings,
  DateTime start,
) {
  final parts = <String>[];

  switch (settings.frequency) {
    case RepeatFrequency.daily:
      parts.add(l10n.repeatEveryDay(settings.interval));
    case RepeatFrequency.weekly:
      parts.add(l10n.repeatEveryWeek(settings.interval));
      final days = (settings.weekdays.isEmpty
              ? <int>{start.weekday}
              : settings.weekdays)
          .toList()
        ..sort();
      parts.add(
        l10n.repeatOnDays(days.map((d) => weekdayName(locale, d)).join(', ')),
      );
    case RepeatFrequency.monthly:
      parts.add(l10n.repeatEveryMonth(settings.interval));
      parts.add(
        settings.monthlyLastDay
            ? l10n.repeatOnLastDay
            : l10n.repeatOnDay(start.day),
      );
    case RepeatFrequency.yearly:
      parts.add(l10n.repeatEveryYear(settings.interval));
  }

  switch (settings.endType) {
    case RepeatEnd.never:
      break;
    case RepeatEnd.onDate:
      final until = settings.until;
      if (until != null) {
        parts.add(
          l10n.repeatUntil(DateFormat('d MMM yyyy', locale).format(until)),
        );
      }
    case RepeatEnd.afterCount:
      parts.add(l10n.repeatCount(settings.count ?? 1));
  }

  return parts.join(', ');
}
