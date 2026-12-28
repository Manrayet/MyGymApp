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
                tooltip: 'Open weight',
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
                tooltip: 'Add exercise',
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
                        child: Text(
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
                        ListTile(
                          contentPadding:
                              const EdgeInsets.symmetric(horizontal: 20),
                          title: Text(
                            names[i],
                            style: const TextStyle(fontWeight: FontWeight.w600),
                          ),
                          trailing: const Icon(Icons.arrow_forward_rounded),
                          onTap: () => _open(
                            context,
                            ExerciseDetailScreen(exerciseName: names[i]),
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
              title,
              style: const TextStyle(fontSize: 22, fontWeight: FontWeight.w800),
            ),
          ),
          ...actions,
        ],
      ),
    );
  }
}
