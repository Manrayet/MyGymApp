import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/utils/format_utils.dart';
import '../../../core/utils/id_generator.dart';
import '../../../core/utils/unit_converter.dart';
import '../../../core/widgets/app_dialog.dart';
import '../../../shared/storage/presentation/providers/storage_providers.dart';
import '../../profile/presentation/providers/profile_providers.dart';
import '../../records/domain/entities/personal_record.dart';
import 'dialogs/stats_dialogs.dart';
import 'providers/stats_providers.dart';
import 'widgets/detail_header.dart';
import 'widgets/history_chart.dart';
import 'widgets/history_row.dart';
import '../../../core/l10n/app_strings.dart';
import '../../../core/l10n/tr.dart';

/// Chart pinned on top + History of one exercise.
class ExerciseDetailScreen extends ConsumerStatefulWidget {
  const ExerciseDetailScreen({super.key, required this.exerciseName});

  final String exerciseName;

  @override
  ConsumerState<ExerciseDetailScreen> createState() =>
      _ExerciseDetailScreenState();
}

class _ExerciseDetailScreenState extends ConsumerState<ExerciseDetailScreen> {
  String? _selectedId;

  Future<void> _edit([PersonalRecord? initial]) async {
    final unit = ref.read(userProfileProvider).weightUnit;
    final data = ref.read(appDataProvider.notifier);
    final result = await showRecordDialog(context, unit, initial: initial);
    if (result == null) return;
    await data.upsertRecord(
      PersonalRecord(
        id: initial?.id ?? generateId(),
        exerciseName: initial?.exerciseName ?? widget.exerciseName,
        weightKg: result.weightKg,
        reps: result.reps,
        date: result.date,
      ),
    );
  }

  Future<void> _remove(PersonalRecord record) async {
    final data = ref.read(appDataProvider.notifier);
    final confirmed = await showConfirmDialog(
      context,
      title: 'Remove record?',
      message: 'It will also disappear from the chart.',
      confirmLabel: 'Remove',
    );
    if (!confirmed) return;
    // Keep the exercise listed even if this was its last record.
    await data.trackExercise(record.exerciseName);
    await data.deleteRecord(record.id);
  }

  @override
  Widget build(BuildContext context) {
    final unit = ref.watch(userProfileProvider.select((p) => p.weightUnit));
    final name = widget.exerciseName.toLowerCase();
    final records = ref
        .watch(recordsProvider)
        .where((r) => r.exerciseName.toLowerCase() == name)
        .toList();

    String describe(double kg) => formatLoad(kg, unit);

    return Scaffold(
      body: SafeArea(
        child: Column(
          children: [
            DetailHeader(
              title: widget.exerciseName,
              addTooltip: 'Add record',
              onAdd: _edit,
            ),
            Padding(
              padding: const EdgeInsets.fromLTRB(24, 8, 24, 16),
              child: HistoryChart(
                points: [
                  for (final r in records)
                    (
                      id: r.id,
                      date: r.date,
                      value: UnitConverter.weightToDisplay(r.weightKg, unit),
                    ),
                ],
                labelOf: (v) => v <= 0
                    ? context.tr('Bodyweight')
                    : '${formatNumber(v)} ${UnitConverter.weightLabel(unit)}',
                emptyText: 'No records yet',
                selectedId: _selectedId,
                onSelected: (id) => setState(() => _selectedId = id),
              ),
            ),
            const Padding(
              padding: EdgeInsets.symmetric(horizontal: 24),
              child: Align(
                alignment: Alignment.centerLeft,
                child: Tr(
                  'History',
                  style: TextStyle(fontSize: 20, fontWeight: FontWeight.w700),
                ),
              ),
            ),
            Expanded(
              child: ListView(
                padding: const EdgeInsets.fromLTRB(12, 8, 12, 32),
                children: [
                  for (final r in records.reversed)
                    HistoryRow(
                      key: ValueKey(r.id),
                      title:
                          '${describe(r.weightKg)} - ${r.reps} ${context.tr('reps')}',
                      date: r.date,
                      selected: r.id == _selectedId,
                      onTap: () => setState(() => _selectedId = r.id),
                      onModify: () => _edit(r),
                      onRemove: () => _remove(r),
                    ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}
