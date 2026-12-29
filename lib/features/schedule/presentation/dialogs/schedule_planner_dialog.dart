import 'package:flutter/material.dart';

import '../../../../core/utils/app_dates.dart';
import '../../../../core/widgets/app_dialog.dart';
import '../../../../core/widgets/month_calendar.dart';
import '../../domain/entities/workout_schedule.dart';
import '../../../../core/l10n/app_strings.dart';
import '../../../../core/l10n/tr.dart';

/// Interactive calendar to replicate [source] on future days (max 3 months).
/// By default every same-weekday date is selected; tap days to add/remove.
/// Returns the chosen dates (sorted), or null if cancelled.
Future<List<DateTime>?> showSchedulePlanner(
  BuildContext context, {
  required WorkoutSchedule source,
}) {
  return showAppDialog<List<DateTime>>(
    context: context,
    builder: (_) => _PlannerDialog(source: source),
  );
}

class _PlannerDialog extends StatefulWidget {
  const _PlannerDialog({required this.source});

  final WorkoutSchedule source;

  @override
  State<_PlannerDialog> createState() => _PlannerDialogState();
}

class _PlannerDialogState extends State<_PlannerDialog> {
  late final DateTime _first = AppDates.dateOnly(DateTime.now());
  late final DateTime _last = AppDates.addMonths(_first, 3);
  late final DateTime _sourceDay = AppDates.dateOnly(widget.source.scheduledDate);
  late Set<DateTime> _selected = _sameWeekday();

  /// Every date (today .. +3 months) falling on the same weekday as the source.
  Set<DateTime> _sameWeekday() {
    final out = <DateTime>{};
    for (var d = _first; !d.isAfter(_last); d = AppDates.addDays(d, 1)) {
      if (d.weekday == _sourceDay.weekday && !AppDates.isSameDay(d, _sourceDay)) {
        out.add(d);
      }
    }
    return out;
  }

  void _toggle(DateTime day) {
    setState(() {
      final next = {..._selected};
      if (!next.remove(day)) next.add(day);
      _selected = next;
    });
  }

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    final count = _selected.length;
    final weekday = AppDates.weekdayName(_sourceDay.weekday);

    return AppDialogSurface(
      title: '${context.tr('Schedule')} "${widget.source.title}"',
      subtitle: context.tr(
        'Pick days up to {n}',
        '${AppDates.dayMonth(_last)} ${_last.year}',
      ),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          MonthCalendar(
            firstDate: _first,
            lastDate: _last,
            focusDate: _selected.isEmpty
                ? _first
                : (_selected.toList()..sort()).first,
            isSelected: (d) => _selected.contains(d),
            isEnabled: (d) => !AppDates.isSameDay(d, _sourceDay),
            onDayTap: _toggle,
          ),
          const SizedBox(height: 8),
          Row(
            children: [
              TextButton(
                onPressed: () => setState(() => _selected = _sameWeekday()),
                child: Text(context.tr('Every {n}', weekday)),
              ),
              TextButton(
                onPressed: _selected.isEmpty
                    ? null
                    : () => setState(() => _selected = {}),
                child: const Tr('Clear'),
              ),
            ],
          ),
          const SizedBox(height: 4),
          Align(
            alignment: Alignment.centerLeft,
            child: Text(
              count == 0
                  ? context.tr('No days selected')
                  : context.tr('Copies to create: {n}', count),
              style: TextStyle(color: scheme.onSurfaceVariant, fontSize: 13),
            ),
          ),
        ],
      ),
      actions: [
        TextButton(
          onPressed: () => Navigator.of(context).pop(),
          child: const Tr('Cancel'),
        ),
        FilledButton(
          style: FilledButton.styleFrom(minimumSize: const Size(110, 44)),
          onPressed: count == 0
              ? null
              : () => Navigator.of(context).pop(_selected.toList()..sort()),
          child: Text(
            count == 0
                ? context.tr('Schedule')
                : '${context.tr('Schedule')} ($count)',
          ),
        ),
      ],
    );
  }
}
