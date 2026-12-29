import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/navigation/app_routes.dart';
import '../../../core/utils/format_utils.dart';
import '../../../core/utils/unit_converter.dart';
import '../../../shared/storage/presentation/providers/photo_providers.dart';
import '../../profile/presentation/providers/profile_providers.dart';
import '../../records/domain/entities/weight_entry.dart';
import 'providers/stats_providers.dart';
import 'weight_actions.dart';
import 'widgets/detail_header.dart';
import 'widgets/history_chart.dart';
import 'widgets/history_row.dart';
import 'widgets/photo_thumb.dart';
import 'widgets/photo_viewer.dart';
import '../../../core/l10n/app_strings.dart';
import '../../../core/l10n/tr.dart';

/// Chart pinned on top (so the tooltip stays visible) + body weight History.
class WeightDetailScreen extends ConsumerStatefulWidget {
  const WeightDetailScreen({super.key});

  @override
  ConsumerState<WeightDetailScreen> createState() => _WeightDetailScreenState();
}

class _WeightDetailScreenState extends ConsumerState<WeightDetailScreen> {
  String? _selectedId;

  @override
  Widget build(BuildContext context) {
    final profile = ref.watch(userProfileProvider);
    final unit = profile.weightUnit;
    final weights = ref.watch(weightEntriesProvider);
    // Resolve the photo folder early, so thumbnails and dialogs have it.
    ref.watch(photoDirectoryProvider);

    return Scaffold(
      body: SafeArea(
        child: Column(
          children: [
            DetailHeader(
              title: context.tr('Weight'),
              addTooltip: 'Add weight',
              onAdd: () => editWeight(context, ref),
            ),
            Padding(
              padding: const EdgeInsets.fromLTRB(24, 8, 24, 16),
              child: HistoryChart(
                points: [
                  for (final w in weights)
                    (
                      id: w.id,
                      date: w.date,
                      value: UnitConverter.weightToDisplay(w.weightKg, unit),
                    ),
                ],
                labelOf: (v) =>
                    '${formatNumber(v)} ${UnitConverter.weightLabel(unit)}',
                emptyText: 'No weight logged yet',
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
                  for (final w in weights.reversed)
                    HistoryRow(
                      key: ValueKey(w.id),
                      title: formatBodyWeight(w.weightKg, unit),
                      date: w.date,
                      selected: w.id == _selectedId,
                      onTap: () => setState(() => _selectedId = w.id),
                      onModify: () => editWeight(context, ref, initial: w),
                      onRemove: () => removeWeight(context, ref, w),
                      trailing: _Trailing(
                        entry: w,
                        // A per-record height overrides the profile one.
                        meters: (w.heightCm ?? profile.heightCm) / 100,
                      ),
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

/// Compact BMI chip + photo thumbnail. Without a photo the space is simply
/// left blank (no gray box), so the chips stay aligned.
class _Trailing extends StatelessWidget {
  const _Trailing({required this.entry, required this.meters});

  final WeightEntry entry;
  final double meters;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    final photo = entry.photo;

    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        if (meters > 0)
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
            decoration: ShapeDecoration(
              shape: StadiumBorder(
                side: BorderSide(color: scheme.outlineVariant),
              ),
            ),
            child: Text(
              'BMI ${(entry.weightKg / (meters * meters)).toStringAsFixed(1)}',
              style: TextStyle(
                color: scheme.onSurfaceVariant,
                fontSize: 12,
                fontWeight: FontWeight.w600,
              ),
            ),
          ),
        const SizedBox(width: 12),
        SizedBox.square(
          dimension: 52,
          child: photo == null
              ? null
              : Semantics(
                  button: true,
                  label: context.tr('Open photo'),
                  child: GestureDetector(
                    onTap: () => Navigator.of(context).push(
                      fadeRoute(PhotoViewerScreen(initialId: entry.id)),
                    ),
                    child: Hero(
                      tag: photoHeroTag(entry.id),
                      child: ClipRRect(
                        borderRadius: BorderRadius.circular(12),
                        child: StoredPhoto(name: photo, cacheWidth: 200),
                      ),
                    ),
                  ),
                ),
        ),
      ],
    );
  }
}
