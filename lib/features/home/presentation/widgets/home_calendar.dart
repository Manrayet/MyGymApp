import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../core/l10n/app_strings.dart';
import '../../../../core/theme/app_surfaces.dart';
import '../../../../core/utils/app_dates.dart';
import '../../../../core/widgets/month_calendar.dart';
import '../../../../core/widgets/round_icon_button.dart';
import '../../../../core/widgets/smooth_switcher.dart';
import '../../../schedule/presentation/providers/schedule_providers.dart';

/// Home header: selected date + horizontally scrollable week strip that
/// expands into a month view (and back) with a smooth size animation.
class HomeCalendar extends ConsumerStatefulWidget {
  const HomeCalendar({super.key});

  @override
  ConsumerState<HomeCalendar> createState() => _HomeCalendarState();
}

class _HomeCalendarState extends ConsumerState<HomeCalendar> {
  static const int _range = 365; // days selectable before/after today

  late final DateTime _anchor = AppDates.dateOnly(DateTime.now());
  bool _expanded = false;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    final selected = ref.watch(selectedDateProvider);
    final marked = ref.watch(scheduledDaysProvider);
    final isToday = AppDates.isSameDay(selected, _anchor);
    final notifier = ref.read(selectedDateProvider.notifier);
    // Also subscribes to the locale, so month names update immediately.
    final todayLabel = context.tr('today');

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Padding(
          padding: const EdgeInsets.symmetric(horizontal: 24),
          child: Row(
            children: [
              Expanded(
                // The date slides/fades when the selected day changes.
                child: AnimatedSwitcher(
                  duration: const Duration(milliseconds: 260),
                  switchInCurve: Curves.easeOutCubic,
                  switchOutCurve: Curves.easeInCubic,
                  layoutBuilder: (current, previous) => Stack(
                    alignment: Alignment.centerLeft,
                    children: [...previous, if (current != null) current],
                  ),
                  transitionBuilder: (child, animation) => FadeTransition(
                    opacity: animation,
                    child: SlideTransition(
                      position: Tween<Offset>(
                        begin: const Offset(0, 0.25),
                        end: Offset.zero,
                      ).animate(animation),
                      child: child,
                    ),
                  ),
                  child: Column(
                    key: ValueKey(selected),
                    mainAxisSize: MainAxisSize.min,
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        AppDates.dayMonth(selected),
                        style: const TextStyle(fontSize: 28, fontWeight: FontWeight.w800),
                      ),
                      Text(
                        '${AppDates.weekdayName(selected.weekday)} ${selected.year}',
                        style: TextStyle(color: scheme.onSurfaceVariant),
                      ),
                    ],
                  ),
                ),
              ),
              AnimatedSwitcher(
                duration: const Duration(milliseconds: 200),
                transitionBuilder: (child, animation) => FadeTransition(
                  opacity: animation,
                  child: ScaleTransition(scale: animation, child: child),
                ),
                child: isToday
                    ? const SizedBox.shrink(key: ValueKey('no-today'))
                    : TextButton(
                        key: const ValueKey('today'),
                        onPressed: () => notifier.setDate(_anchor),
                        child: Text(todayLabel),
                      ),
              ),
              const SizedBox(width: 4),
              RoundIconButton(
                icon: _expanded
                    ? Icons.keyboard_arrow_up_rounded
                    : Icons.calendar_month_rounded,
                tooltip: _expanded ? 'Collapse calendar' : 'Expand calendar',
                onPressed: () => setState(() => _expanded = !_expanded),
              ),
            ],
          ),
        ),
        const SizedBox(height: 16),
        SmoothSwitcher(
          duration: const Duration(milliseconds: 380),
          child: _expanded
              ? Padding(
                  key: const ValueKey('month'),
                  padding: const EdgeInsets.symmetric(horizontal: 24),
                  child: Container(
                    padding: const EdgeInsets.all(12),
                    decoration: BoxDecoration(
                      color: scheme.cardFill,
                      borderRadius: BorderRadius.circular(24),
                    ),
                    child: MonthCalendar(
                      firstDate: AppDates.addDays(_anchor, -_range),
                      lastDate: AppDates.addDays(_anchor, _range),
                      focusDate: selected,
                      isSelected: (d) => AppDates.isSameDay(d, selected),
                      hasMarker: marked.contains,
                      onDayTap: notifier.setDate,
                    ),
                  ),
                )
              : _WeekStrip(
                  key: const ValueKey('week'),
                  anchor: _anchor,
                  range: _range,
                ),
        ),
      ],
    );
  }
}

/// Continuous horizontal list of days. The selected day is kept centered.
class _WeekStrip extends ConsumerStatefulWidget {
  const _WeekStrip({super.key, required this.anchor, required this.range});

  final DateTime anchor;
  final int range;

  @override
  ConsumerState<_WeekStrip> createState() => _WeekStripState();
}

class _WeekStripState extends ConsumerState<_WeekStrip> {
  static const double _extent = 60;

  late final ScrollController _controller;

  /// With half-viewport padding, item i is centered at offset i * extent.
  double _offsetFor(DateTime date) {
    final index = (AppDates.daysBetween(widget.anchor, date) + widget.range)
        .clamp(0, widget.range * 2)
        .toInt();
    return index * _extent;
  }

  @override
  void initState() {
    super.initState();
    _controller = ScrollController(
      initialScrollOffset: _offsetFor(ref.read(selectedDateProvider)),
    );
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    final selected = ref.watch(selectedDateProvider);
    final marked = ref.watch(scheduledDaysProvider);

    ref.listen<DateTime>(selectedDateProvider, (previous, next) {
      if (!_controller.hasClients) return;
      final target = math.min(
        _offsetFor(next),
        _controller.position.maxScrollExtent,
      );
      _controller.animateTo(
        target,
        duration: const Duration(milliseconds: 360),
        curve: Curves.easeOutCubic,
      );
    });

    return SizedBox(
      height: 84,
      child: LayoutBuilder(
        builder: (context, box) {
          final sidePadding = math.max(0.0, box.maxWidth / 2 - _extent / 2);

          return ListView.builder(
            controller: _controller,
            scrollDirection: Axis.horizontal,
            itemExtent: _extent,
            itemCount: widget.range * 2 + 1,
            padding: EdgeInsets.symmetric(horizontal: sidePadding),
            itemBuilder: (context, i) {
              final date = AppDates.addDays(widget.anchor, i - widget.range);
              final isSelected = AppDates.isSameDay(date, selected);
              final isToday = AppDates.isSameDay(date, widget.anchor);
              final hasWorkout = marked.contains(date);

              return Padding(
                padding: const EdgeInsets.symmetric(horizontal: 4),
                child: GestureDetector(
                  behavior: HitTestBehavior.opaque,
                  onTap: () => ref.read(selectedDateProvider.notifier).setDate(date),
                  child: AnimatedContainer(
                    duration: const Duration(milliseconds: 260),
                    curve: Curves.easeOutCubic,
                    decoration: ShapeDecoration(
                      color: isSelected ? scheme.primary : scheme.cardFill,
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(20),
                        side: BorderSide(
                          color: isToday && !isSelected
                              ? scheme.primary
                              : Colors.transparent,
                          width: isToday && !isSelected ? 1.5 : 1,
                        ),
                      ),
                    ),
                    child: Column(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        AnimatedDefaultTextStyle(
                          duration: const Duration(milliseconds: 260),
                          style: TextStyle(
                            fontSize: 12,
                            color: isSelected
                                ? scheme.onPrimary.withValues(alpha: 0.8)
                                : scheme.onSurfaceVariant,
                          ),
                          child: Text(AppDates.weekdayShort(date.weekday)),
                        ),
                        const SizedBox(height: 4),
                        AnimatedDefaultTextStyle(
                          duration: const Duration(milliseconds: 260),
                          style: TextStyle(
                            fontSize: 20,
                            fontWeight: FontWeight.w700,
                            color: isSelected ? scheme.onPrimary : scheme.onSurface,
                          ),
                          child: Text('${date.day}'),
                        ),
                        const SizedBox(height: 4),
                        Container(
                          width: 5,
                          height: 5,
                          decoration: BoxDecoration(
                            shape: BoxShape.circle,
                            color: hasWorkout
                                ? (isSelected
                                    ? scheme.onPrimary
                                    : scheme.onSurface.withValues(alpha: 0.55))
                                : Colors.transparent,
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
              );
            },
          );
        },
      ),
    );
  }
}
