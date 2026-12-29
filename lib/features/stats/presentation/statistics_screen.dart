import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/navigation/app_routes.dart';
import '../../../core/utils/format_utils.dart';
import '../../../core/utils/unit_converter.dart';
import '../../../shared/storage/presentation/providers/storage_providers.dart';
import '../../profile/presentation/providers/profile_providers.dart';
import 'dialogs/stats_dialogs.dart';
import 'exercise_detail_screen.dart';
import 'providers/stats_providers.dart';
import 'weight_detail_screen.dart';
import 'widgets/history_chart.dart';
import '../../../core/l10n/app_strings.dart';
import '../../../core/l10n/tr.dart';
import '../../../core/utils/haptics.dart';
import '../../../core/widgets/popover_menu.dart';
import '../../../core/widgets/app_dialog.dart';

/// Statistics tab: body weight + exercises.
class StatisticsScreen extends ConsumerStatefulWidget {
  const StatisticsScreen({super.key});

  @override
  ConsumerState<StatisticsScreen> createState() => _StatisticsScreenState();
}

class _StatisticsScreenState extends ConsumerState<StatisticsScreen> {
  String? _selectedId;

  Future<void> _addExercise(BuildContext context, WidgetRef ref) async {
    final data = ref.read(appDataProvider.notifier);
    final name = await showExerciseNameDialog(context);
    if (name != null) await data.trackExercise(name);
  }

  Future<void> _exerciseMenu(BuildContext tileContext, String name) async {
    Haptics.medium();
    final data = ref.read(appDataProvider.notifier);
    final rename = await showPopoverMenu<bool>(
      anchorContext: tileContext,
      width: 210,
      entries: const [
        PopoverMenuEntry.item(
          value: true,
          icon: Icons.edit_outlined,
          label: 'Rename',
        ),
        PopoverMenuEntry.item(
          value: false,
          icon: Icons.delete_outline_rounded,
          label: 'Delete',
          destructive: true,
        ),
      ],
    );
    if (rename == null || !mounted) return;

    if (rename) {
      final next = await showExerciseNameDialog(context, initial: name);
      if (next == null || next == name) return;
      final taken = ref
          .read(exerciseNamesProvider)
          .any((n) => n.toLowerCase() == next.toLowerCase() && n != name);
      if (!mounted) return;
      if (taken) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Tr('An exercise with this name already exists'),
          ),
        );
        return;
      }
      await data.renameExercise(name, next);
    } else {
      final ok = await showConfirmDialog(
        context,
        title: 'Delete exercise?',
        message: 'Its whole history will be deleted.',
        confirmLabel: 'Delete',
      );
      if (ok) await data.deleteExercise(name);
    }
  }

  void _open(BuildContext context, Widget page) =>
      Navigator.of(context).push(detailRoute(page));

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    final unit = ref.watch(userProfileProvider.select((p) => p.weightUnit));
    final weights = ref.watch(weightEntriesProvider);
    final names = ref.watch(exerciseNamesProvider);

    return SafeArea(
      bottom: false,
      child: ListView(
        padding: EdgeInsets.fromLTRB(
          24,
          16,
          24,
          24 + MediaQuery.paddingOf(context).bottom,
        ),
        children: [
          _SectionTitle(
            title: 'Weight',
            actions: [
              IconButton(
                tooltip: context.tr('Open weight'),
                onPressed: () => _open(context, const WeightDetailScreen()),
                icon: const Icon(Icons.arrow_forward_rounded),
              ),
            ],
          ),
          HistoryChart(
            points: [
              for (final w in weights)
                (
                  id: w.id,
                  date: w.date,
                  value: UnitConverter.weightToDisplay(w.weightKg, unit),
                ),
            ],
            labelOf: (v) => '${formatNumber(v)} ${UnitConverter.weightLabel(unit)}',
            emptyText: 'No weight logged yet',
            selectedId: _selectedId,
            onSelected: (id) => setState(() => _selectedId = id),
          ),
          const SizedBox(height: 28),
          _SectionTitle(
            title: 'Exercises',
            actions: [
              IconButton(
                tooltip: context.tr('Add exercise'),
                onPressed: () => _addExercise(context, ref),
                icon: const Icon(Icons.add_rounded),
              ),
            ],
          ),
          Material(
            color: scheme.surfaceContainerHighest,
            borderRadius: BorderRadius.circular(24),
            clipBehavior: Clip.antiAlias,
            child: names.isEmpty
                ? InkWell(
                    onTap: () => _addExercise(context, ref),
                    child: const Padding(
                      padding: EdgeInsets.all(24),
                      child: Center(
                        child: Tr(
                          'Add an exercise',
                          style: TextStyle(fontWeight: FontWeight.w600),
                        ),
                      ),
                    ),
                  )
                : Column(
                    children: [
                      for (var i = 0; i < names.length; i++) ...[
                        if (i > 0)
                          Divider(
                            indent: 20,
                            endIndent: 20,
                            color: scheme.outline.withValues(alpha: 0.35),
                          ),
                        // Long press: rename or delete.
                        Builder(
                          builder: (tileContext) => ListTile(
                            contentPadding:
                                const EdgeInsets.symmetric(horizontal: 20),
                            title: Text(
                              names[i],
                              style:
                                  const TextStyle(fontWeight: FontWeight.w600),
                            ),
                            trailing: const Icon(Icons.arrow_forward_rounded),
                            onTap: () => _open(
                              context,
                              ExerciseDetailScreen(exerciseName: names[i]),
                            ),
                            onLongPress: () =>
                                _exerciseMenu(tileContext, names[i]),
                          ),
                        ),
                      ],
                    ],
                  ),
          ),
        ],
      ),
    );
  }
}

class _SectionTitle extends StatelessWidget {
  const _SectionTitle({required this.title, required this.actions});

  final String title;
  final List<Widget> actions;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 8),
      child: Row(
        children: [
          Expanded(
            child: Text(
              context.tr(title),
              style: const TextStyle(fontSize: 22, fontWeight: FontWeight.w800),
            ),
          ),
          ...actions,
        ],
      ),
    );
  }
}
