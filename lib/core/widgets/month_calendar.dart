import 'package:flutter/material.dart';

import '../utils/app_dates.dart';

/// Month grid (weeks start on Monday). Stateless w.r.t. selection: the parent
/// decides what is selected, marked or disabled.
class MonthCalendar extends StatefulWidget {
  const MonthCalendar({
    super.key,
    required this.firstDate,
    required this.lastDate,
    required this.isSelected,
    required this.onDayTap,
    this.hasMarker,
    this.isEnabled,
    this.focusDate,
  });

  final DateTime firstDate;
  final DateTime lastDate;
  final bool Function(DateTime day) isSelected;
  final ValueChanged<DateTime> onDayTap;
  final bool Function(DateTime day)? hasMarker;

  /// Extra rule on top of [firstDate]/[lastDate].
  final bool Function(DateTime day)? isEnabled;

  /// When this changes, the visible month jumps to it.
  final DateTime? focusDate;

  @override
  State<MonthCalendar> createState() => _MonthCalendarState();
}

class _MonthCalendarState extends State<MonthCalendar> {
  static const double _cell = 44;
  static const _weekdayLetters = ['M', 'T', 'W', 'T', 'F', 'S', 'S'];

  late DateTime _month;

  static int _index(DateTime d) => d.year * 12 + d.month - 1;

  DateTime _clampMonth(DateTime d) {
    final i = _index(d)
        .clamp(_index(widget.firstDate), _index(widget.lastDate))
        .toInt();
    return DateTime(i ~/ 12, i % 12 + 1);
  }

  @override
  void initState() {
    super.initState();
    _month = _clampMonth(widget.focusDate ?? DateTime.now());
  }

  @override
  void didUpdateWidget(MonthCalendar oldWidget) {
    super.didUpdateWidget(oldWidget);
    final f = widget.focusDate;
    final o = oldWidget.focusDate;
    if (f != null && (o == null || !AppDates.isSameDay(f, o))) {
      _month = _clampMonth(f);
    }
  }

  bool get _canPrev => _index(_month) > _index(widget.firstDate);
  bool get _canNext => _index(_month) < _index(widget.lastDate);

  void _shift(int delta) =>
      setState(() => _month = DateTime(_month.year, _month.month + delta));

  bool _enabled(DateTime d) =>
      !d.isBefore(AppDates.dateOnly(widget.firstDate)) &&
      !d.isAfter(AppDates.dateOnly(widget.lastDate)) &&
      (widget.isEnabled?.call(d) ?? true);

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    final first = DateTime(_month.year, _month.month, 1);
    final offset = first.weekday - 1;
    final daysInMonth = DateTime(_month.year, _month.month + 1, 0).day;
    final rows = ((offset + daysInMonth) / 7).ceil();

    return Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        Row(
          children: [
            IconButton(
              onPressed: _canPrev ? () => _shift(-1) : null,
              icon: const Icon(Icons.chevron_left_rounded),
            ),
            Expanded(
              child: Text(
                '${AppDates.monthName(_month.month)} ${_month.year}',
                textAlign: TextAlign.center,
                style: const TextStyle(fontSize: 16, fontWeight: FontWeight.w600),
              ),
            ),
            IconButton(
              onPressed: _canNext ? () => _shift(1) : null,
              icon: const Icon(Icons.chevron_right_rounded),
            ),
          ],
        ),
        const SizedBox(height: 4),
        Row(
          children: [
            for (final letter in _weekdayLetters)
              Expanded(
                child: Center(
                  child: Text(
                    letter,
                    style: TextStyle(
                      fontSize: 12,
                      fontWeight: FontWeight.w600,
                      color: scheme.onSurfaceVariant,
                    ),
                  ),
                ),
              ),
          ],
        ),
        const SizedBox(height: 4),
        for (var r = 0; r < rows; r++)
          Row(
            children: [
              for (var c = 0; c < 7; c++)
                Expanded(child: _buildCell(context, r * 7 + c - offset + 1, daysInMonth)),
            ],
          ),
      ],
    );
  }

  Widget _buildCell(BuildContext context, int day, int daysInMonth) {
    if (day < 1 || day > daysInMonth) return const SizedBox(height: _cell);

    final scheme = Theme.of(context).colorScheme;
    final date = DateTime(_month.year, _month.month, day);
    final enabled = _enabled(date);
    final selected = widget.isSelected(date);
    final isToday = AppDates.isSameDay(date, DateTime.now());
    final marker = widget.hasMarker?.call(date) ?? false;

    final textColor = selected
        ? scheme.onPrimary
        : enabled
            ? scheme.onSurface
            : scheme.outline.withValues(alpha: 0.45);

    return GestureDetector(
      behavior: HitTestBehavior.opaque,
      onTap: enabled ? () => widget.onDayTap(date) : null,
      child: SizedBox(
        height: _cell,
        child: Center(
          child: AnimatedContainer(
            duration: const Duration(milliseconds: 180),
            width: 38,
            height: 38,
            decoration: BoxDecoration(
              shape: BoxShape.circle,
              color: selected ? scheme.primary : Colors.transparent,
              border: isToday && !selected
                  ? Border.all(color: scheme.primary, width: 1.5)
                  : null,
            ),
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Text(
                  '$day',
                  style: TextStyle(
                    fontSize: 14,
                    fontWeight: selected || isToday ? FontWeight.w700 : FontWeight.w500,
                    color: textColor,
                  ),
                ),
                if (marker) ...[
                  const SizedBox(height: 2),
                  Container(
                    width: 4,
                    height: 4,
                    decoration: BoxDecoration(
                      shape: BoxShape.circle,
                      color: selected
                          ? scheme.onPrimary
                          : scheme.onSurface.withValues(alpha: 0.55),
                    ),
                  ),
                ],
              ],
            ),
          ),
        ),
      ),
    );
  }
}
