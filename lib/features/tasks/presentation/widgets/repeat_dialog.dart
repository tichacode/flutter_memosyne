import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:intl/intl.dart';
import 'package:memosyne/core/utils/date_keys.dart';
import 'package:memosyne/features/tasks/data/repeat_settings.dart';
import 'package:memosyne/features/tasks/presentation/widgets/repeat_summary.dart';
import 'package:memosyne/l10n/app_localizations.dart';

/// Result of the Repeat popup. [settings] null = "Does not repeat".
/// (The dialog itself returns null when it is closed without Done.)
class RepeatDialogResult {
  const RepeatDialogResult(this.settings);

  final RepeatSettings? settings;
}

Future<RepeatDialogResult?> showRepeatDialog(
  BuildContext context, {
  required DateTime startDate,
  required RepeatSettings? current,
}) {
  return showDialog<RepeatDialogResult>(
    context: context,
    builder: (_) => _RepeatDialog(startDate: startDate, current: current),
  );
}

/// Used by swipe-Delete on a repeating task (until part 2G).
Future<bool> confirmDeleteAllRepeats(BuildContext context) async {
  final l10n = AppLocalizations.of(context)!;
  final result = await showDialog<bool>(
    context: context,
    builder: (dialogContext) => AlertDialog(
      title: Text(l10n.deleteRepeatsTitle),
      content: Text(l10n.deleteRepeatsMessage),
      actions: [
        TextButton(
          onPressed: () => Navigator.of(dialogContext).pop(false),
          child: Text(l10n.cancel),
        ),
        FilledButton(
          onPressed: () => Navigator.of(dialogContext).pop(true),
          child: Text(l10n.delete),
        ),
      ],
    ),
  );
  return result ?? false;
}

class _RepeatDialog extends StatefulWidget {
  const _RepeatDialog({required this.startDate, required this.current});

  final DateTime startDate;
  final RepeatSettings? current;

  @override
  State<_RepeatDialog> createState() => _RepeatDialogState();
}

class _RepeatDialogState extends State<_RepeatDialog> {
  late final DateTime _start;
  late final TextEditingController _interval;
  late final TextEditingController _count;
  RepeatFrequency? _frequency; // null = does not repeat
  late Set<int> _weekdays;
  late bool _lastDay;
  late RepeatEnd _endType;
  DateTime? _until;

  @override
  void initState() {
    super.initState();
    _start = dateOnly(widget.startDate);
    final current = widget.current;
    _frequency = current?.frequency;
    _interval = TextEditingController(text: '${current?.interval ?? 1}');
    _count = TextEditingController(text: '${current?.count ?? 10}');
    _weekdays = <int>{...(current?.weekdays ?? const <int>{})};
    if (_weekdays.isEmpty) _weekdays.add(_start.weekday);
    _lastDay = current?.monthlyLastDay ?? false;
    _endType = current?.endType ?? RepeatEnd.never;
    _until = current?.until;
  }

  @override
  void dispose() {
    _interval.dispose();
    _count.dispose();
    super.dispose();
  }

  void _done() {
    if (_frequency == null) {
      Navigator.of(context).pop(const RepeatDialogResult(null));
      return;
    }
    final interval = (int.tryParse(_interval.text) ?? 1).clamp(1, 999).toInt();
    final count = (int.tryParse(_count.text) ?? 1).clamp(1, 999).toInt();
    var until = _until ?? addDays(_start, 30);
    if (until.isBefore(_start)) until = _start;

    Navigator.of(context).pop(
      RepeatDialogResult(
        RepeatSettings(
          frequency: _frequency!,
          interval: interval,
          weekdays: _weekdays,
          monthlyLastDay: _lastDay,
          endType: _endType,
          until: _endType == RepeatEnd.onDate ? until : null,
          count: _endType == RepeatEnd.afterCount ? count : null,
        ),
      ),
    );
  }

  Future<void> _pickUntil() async {
    final picked = await showDatePicker(
      context: context,
      initialDate: _until ?? addDays(_start, 30),
      firstDate: _start,
      lastDate: DateTime(2100),
    );
    if (picked != null) setState(() => _until = dateOnly(picked));
  }

  Widget _chip(String label, bool selected, VoidCallback onTap) {
    return ChoiceChip(
      label: Text(label),
      selected: selected,
      onSelected: (_) => onTap(),
    );
  }

  String _unitLabel(AppLocalizations l10n) {
    switch (_frequency) {
      case RepeatFrequency.daily:
        return l10n.repeatUnitDay;
      case RepeatFrequency.weekly:
        return l10n.repeatUnitWeek;
      case RepeatFrequency.monthly:
        return l10n.repeatUnitMonth;
      case RepeatFrequency.yearly:
        return l10n.repeatUnitYear;
      case null:
        return '';
    }
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final locale = Localizations.localeOf(context).toString();
    final frequency = _frequency;

    // Warnings about dates that do not exist in every month / year.
    String? warning;
    if (frequency == RepeatFrequency.monthly &&
        !_lastDay &&
        _start.day >= 29) {
      warning = l10n.repeatWarnMonthly(_start.day);
    } else if (frequency == RepeatFrequency.yearly &&
        _start.month == 2 &&
        _start.day == 29) {
      warning = l10n.repeatWarnLeap;
    }

    return AlertDialog(
      scrollable: true,
      title: Text(l10n.repeatTitle),
      content: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Wrap(
            spacing: 8,
            runSpacing: 4,
            children: [
              _chip(
                l10n.doesNotRepeat,
                frequency == null,
                () => setState(() => _frequency = null),
              ),
              _chip(
                l10n.repeatDaily,
                frequency == RepeatFrequency.daily,
                () => setState(() => _frequency = RepeatFrequency.daily),
              ),
              _chip(
                l10n.repeatWeekly,
                frequency == RepeatFrequency.weekly,
                () => setState(() => _frequency = RepeatFrequency.weekly),
              ),
              _chip(
                l10n.repeatMonthly,
                frequency == RepeatFrequency.monthly,
                () => setState(() => _frequency = RepeatFrequency.monthly),
              ),
              _chip(
                l10n.repeatYearly,
                frequency == RepeatFrequency.yearly,
                () => setState(() => _frequency = RepeatFrequency.yearly),
              ),
            ],
          ),
          if (frequency != null) ...[
            const SizedBox(height: 16),
            Row(
              children: [
                Text(l10n.repeatEveryLabel),
                const SizedBox(width: 12),
                SizedBox(
                  width: 64,
                  child: TextField(
                    controller: _interval,
                    keyboardType: TextInputType.number,
                    inputFormatters: [FilteringTextInputFormatter.digitsOnly],
                    textAlign: TextAlign.center,
                    maxLength: 3,
                    decoration: const InputDecoration(
                      counterText: '',
                      isDense: true,
                    ),
                  ),
                ),
                const SizedBox(width: 12),
                Text(_unitLabel(l10n)),
              ],
            ),
            if (frequency == RepeatFrequency.weekly) ...[
              const SizedBox(height: 12),
              Wrap(
                spacing: 6,
                children: [
                  for (final day in const [7, 1, 2, 3, 4, 5, 6])
                    FilterChip(
                      label: Text(weekdayName(locale, day)),
                      selected: _weekdays.contains(day),
                      onSelected: (selected) => setState(() {
                        if (selected) {
                          _weekdays.add(day);
                        } else if (_weekdays.length > 1) {
                          _weekdays.remove(day); // keep at least one day
                        }
                      }),
                    ),
                ],
              ),
            ],
            if (frequency == RepeatFrequency.monthly) ...[
              const SizedBox(height: 12),
              Wrap(
                spacing: 8,
                children: [
                  _chip(
                    l10n.repeatOnDay(_start.day),
                    !_lastDay,
                    () => setState(() => _lastDay = false),
                  ),
                  _chip(
                    l10n.repeatOnLastDay,
                    _lastDay,
                    () => setState(() => _lastDay = true),
                  ),
                ],
              ),
            ],
            if (frequency == RepeatFrequency.yearly) ...[
              const SizedBox(height: 12),
              Text(
                l10n.repeatYearlyInfo(
                  DateFormat('d MMMM', locale).format(_start),
                ),
              ),
            ],
            if (warning != null) ...[
              const SizedBox(height: 12),
              Text(
                warning,
                style: TextStyle(color: Theme.of(context).colorScheme.error),
              ),
            ],
            const SizedBox(height: 16),
            Text(
              l10n.repeatEndsLabel,
              style: const TextStyle(fontWeight: FontWeight.w700),
            ),
            const SizedBox(height: 8),
            Wrap(
              spacing: 8,
              children: [
                _chip(
                  l10n.repeatEndsNever,
                  _endType == RepeatEnd.never,
                  () => setState(() => _endType = RepeatEnd.never),
                ),
                _chip(
                  l10n.repeatEndsOnDate,
                  _endType == RepeatEnd.onDate,
                  () => setState(() => _endType = RepeatEnd.onDate),
                ),
                _chip(
                  l10n.repeatEndsAfter,
                  _endType == RepeatEnd.afterCount,
                  () => setState(() => _endType = RepeatEnd.afterCount),
                ),
              ],
            ),
            if (_endType == RepeatEnd.onDate) ...[
              const SizedBox(height: 8),
              OutlinedButton(
                onPressed: _pickUntil,
                child: Text(
                  DateFormat('dd MMM yyyy', locale)
                      .format(_until ?? addDays(_start, 30)),
                ),
              ),
            ],
            if (_endType == RepeatEnd.afterCount) ...[
              const SizedBox(height: 8),
              Row(
                children: [
                  SizedBox(
                    width: 64,
                    child: TextField(
                      controller: _count,
                      keyboardType: TextInputType.number,
                      inputFormatters: [FilteringTextInputFormatter.digitsOnly],
                      textAlign: TextAlign.center,
                      maxLength: 3,
                      decoration: const InputDecoration(
                        counterText: '',
                        isDense: true,
                      ),
                    ),
                  ),
                  const SizedBox(width: 12),
                  Text(l10n.repeatTimes),
                ],
              ),
            ],
          ],
        ],
      ),
      actions: [
        TextButton(
          onPressed: () => Navigator.of(context).pop(),
          child: Text(l10n.cancel),
        ),
        FilledButton(onPressed: _done, child: Text(l10n.done)),
      ],
    );
  }
}
