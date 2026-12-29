import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../core/navigation/app_routes.dart';
import '../../../../core/utils/app_dates.dart';
import '../../../../core/widgets/round_icon_button.dart';
import '../../../profile/presentation/providers/profile_providers.dart';
import '../../../records/domain/entities/weight_entry.dart';
import '../providers/stats_providers.dart';
import 'compare_screen.dart';
import 'photo_thumb.dart';
import '../../../../core/l10n/tr.dart';

/// Full screen photos in chronological order: swipe or use the arrows.
class PhotoViewerScreen extends ConsumerStatefulWidget {
  const PhotoViewerScreen({super.key, required this.initialId});

  final String initialId;

  @override
  ConsumerState<PhotoViewerScreen> createState() => _PhotoViewerScreenState();
}

class _PhotoViewerScreenState extends ConsumerState<PhotoViewerScreen> {
  late final PageController _pages;
  late int _index;

  List<WeightEntry> _withPhoto(List<WeightEntry> entries) =>
      entries.where((e) => e.photo != null).toList();

  @override
  void initState() {
    super.initState();
    final found = _withPhoto(ref.read(weightEntriesProvider))
        .indexWhere((e) => e.id == widget.initialId);
    _index = found < 0 ? 0 : found;
    _pages = PageController(initialPage: _index);
  }

  @override
  void dispose() {
    _pages.dispose();
    super.dispose();
  }

  void _go(int index) => _pages.animateToPage(
        index,
        duration: const Duration(milliseconds: 300),
        curve: Curves.easeOutCubic,
      );

  Widget _arrow(IconData icon, String tooltip, VoidCallback? onPressed) {
    return AnimatedOpacity(
      opacity: onPressed == null ? 0.25 : 1,
      duration: const Duration(milliseconds: 200),
      child: RoundIconButton(
        icon: icon,
        tooltip: tooltip,
        onPressed: onPressed,
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    final unit = ref.watch(userProfileProvider.select((p) => p.weightUnit));
    final entries = _withPhoto(ref.watch(weightEntriesProvider));
    if (entries.isEmpty) return const Scaffold();
    final index = _index.clamp(0, entries.length - 1).toInt();
    final current = entries[index];

    return Scaffold(
      body: SafeArea(
        child: Column(
          children: [
            Padding(
              padding: const EdgeInsets.fromLTRB(16, 12, 16, 8),
              child: Row(
                children: [
                  RoundIconButton(
                    icon: Icons.arrow_back_ios_new_rounded,
                    tooltip: 'Back',
                    onPressed: () => Navigator.of(context).maybePop(),
                  ),
                  Expanded(
                    child: Column(
                      children: [
                        Text(
                          formatBodyWeight(current.weightKg, unit),
                          style: const TextStyle(
                            fontSize: 20,
                            fontWeight: FontWeight.w800,
                          ),
                        ),
                        Text(
                          AppDates.full(current.date),
                          style: TextStyle(
                            color: scheme.onSurfaceVariant,
                            fontSize: 13,
                          ),
                        ),
                      ],
                    ),
                  ),
                  TextButton(
                    onPressed: entries.length < 2
                        ? null
                        : () => Navigator.of(context).push(
                              detailRoute(CompareScreen(initialId: current.id)),
                            ),
                    child: const Tr('Compare'),
                  ),
                ],
              ),
            ),
            Expanded(
              child: PageView.builder(
                controller: _pages,
                itemCount: entries.length,
                onPageChanged: (i) => setState(() => _index = i),
                itemBuilder: (_, i) => Padding(
                  padding: const EdgeInsets.all(16),
                  child: Hero(
                    tag: photoHeroTag(entries[i].id),
                    child: StoredPhoto(
                      name: entries[i].photo!,
                      fit: BoxFit.contain,
                    ),
                  ),
                ),
              ),
            ),
            Padding(
              padding: const EdgeInsets.fromLTRB(32, 8, 32, 20),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  _arrow(
                    Icons.chevron_left_rounded,
                    'Older photo',
                    index > 0 ? () => _go(index - 1) : null,
                  ),
                  Text(
                    '${index + 1} / ${entries.length}',
                    style: TextStyle(color: scheme.onSurfaceVariant),
                  ),
                  _arrow(
                    Icons.chevron_right_rounded,
                    'Newer photo',
                    index < entries.length - 1 ? () => _go(index + 1) : null,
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
