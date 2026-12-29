import 'dart:io';
import 'dart:ui' as ui;

import 'package:flutter/material.dart';
import 'package:flutter/rendering.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:path_provider/path_provider.dart';

import '../../../../core/utils/app_dates.dart';
import '../../../../core/widgets/pill_toggle.dart';
import '../../../../core/widgets/round_icon_button.dart';
import '../../../../shared/share/share_service.dart';
import '../../../../shared/storage/presentation/providers/photo_providers.dart';
import '../../../profile/presentation/providers/profile_providers.dart';
import '../../../records/domain/entities/weight_entry.dart';
import '../providers/stats_providers.dart';
import 'photo_thumb.dart';
import '../../../../core/l10n/app_strings.dart';
import '../../../../core/l10n/tr.dart';

/// Two photos side by side with date and weight; shares them as one PNG.
class CompareScreen extends ConsumerStatefulWidget {
  const CompareScreen({super.key, required this.initialId});

  /// The photo open in the viewer.
  final String initialId;

  @override
  ConsumerState<CompareScreen> createState() => _CompareScreenState();
}

class _CompareScreenState extends ConsumerState<CompareScreen> {
  final GlobalKey _collage = GlobalKey();
  late final List<String?> _ids;
  int _side = 0;
  bool _sharing = false;

  @override
  void initState() {
    super.initState();
    final entries = ref
        .read(weightEntriesProvider)
        .where((e) => e.photo != null)
        .toList();
    // Default: oldest vs the one being viewed (or vs newest).
    final oldest = entries.isEmpty ? null : entries.first.id;
    final other = widget.initialId == oldest && entries.isNotEmpty
        ? entries.last.id
        : widget.initialId;
    _ids = [oldest, other];
  }

  Future<void> _share(List<WeightEntry> chosen, Rect? origin) async {
    final directory = ref.read(photoDirectoryProvider).value;
    if (directory == null || _sharing) return;
    final messenger = ScaffoldMessenger.of(context);
    setState(() => _sharing = true);
    try {
      // Make sure both pictures are decoded before the capture.
      for (final e in chosen) {
        final file =
            File('${directory.path}${Platform.pathSeparator}${e.photo}');
        await precacheImage(FileImage(file), context);
      }
      await WidgetsBinding.instance.endOfFrame;

      final boundary = _collage.currentContext!.findRenderObject()!
          as RenderRepaintBoundary;
      final image = await boundary.toImage(pixelRatio: 3);
      final data = await image.toByteData(format: ui.ImageByteFormat.png);
      image.dispose();

      final temp = await getTemporaryDirectory();
      final out = File(
        '${temp.path}${Platform.pathSeparator}mygymapp_compare.png',
      );
      await out.writeAsBytes(data!.buffer.asUint8List(), flush: true);
      await ShareService.shareImage(out.path, origin: origin);
    } catch (_) {
      messenger.showSnackBar(
        const SnackBar(content: Tr('Could not create the collage')),
      );
    } finally {
      if (mounted) setState(() => _sharing = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final entries = ref
        .watch(weightEntriesProvider)
        .where((e) => e.photo != null)
        .toList();
    final chosen = [
      for (final id in _ids) ...entries.where((e) => e.id == id),
    ];
    final background = Theme.of(context).scaffoldBackgroundColor;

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
                  const SizedBox(width: 14),
                  const Expanded(
                    child: Tr(
                      'Compare',
                      style:
                          TextStyle(fontSize: 24, fontWeight: FontWeight.w800),
                    ),
                  ),
                  Builder(
                    builder: (buttonContext) => TextButton.icon(
                      onPressed: chosen.length < 2 || _sharing
                          ? null
                          : () {
                              final box = buttonContext.findRenderObject()
                                  as RenderBox?;
                              _share(
                                chosen,
                                box == null
                                    ? null
                                    : box.localToGlobal(Offset.zero) & box.size,
                              );
                            },
                      icon: const Icon(Icons.ios_share_rounded, size: 18),
                      label: const Tr('Share'),
                    ),
                  ),
                ],
              ),
            ),
            Expanded(
              child: Center(
                child: SingleChildScrollView(
                  padding: const EdgeInsets.symmetric(horizontal: 12),
                  // Only what is inside the boundary ends up in the image.
                  child: RepaintBoundary(
                    key: _collage,
                    child: Container(
                      color: background,
                      padding: const EdgeInsets.all(12),
                      child: Row(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          for (var i = 0; i < chosen.length; i++) ...[
                            if (i > 0) const SizedBox(width: 12),
                            Expanded(child: _Side(entry: chosen[i])),
                          ],
                        ],
                      ),
                    ),
                  ),
                ),
              ),
            ),
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 24),
              child: PillToggle<int>(
                expand: true,
                values: const [0, 1],
                selected: _side,
                labelOf: (s) =>
                    context.tr(s == 0 ? 'Change left' : 'Change right'),
                onChanged: (s) => setState(() => _side = s),
              ),
            ),
            SizedBox(
              height: 92,
              child: ListView.separated(
                scrollDirection: Axis.horizontal,
                padding: const EdgeInsets.all(12),
                itemCount: entries.length,
                separatorBuilder: (_, __) => const SizedBox(width: 8),
                itemBuilder: (_, i) => Semantics(
                  button: true,
                  label: AppDates.full(entries[i].date),
                  child: GestureDetector(
                    onTap: () => setState(() => _ids[_side] = entries[i].id),
                    child: AnimatedOpacity(
                      duration: const Duration(milliseconds: 180),
                      opacity: _ids[_side] == entries[i].id ? 1 : 0.45,
                      child: ClipRRect(
                        borderRadius: BorderRadius.circular(12),
                        child: SizedBox.square(
                          dimension: 68,
                          child: StoredPhoto(
                            name: entries[i].photo!,
                            cacheWidth: 200,
                          ),
                        ),
                      ),
                    ),
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _Side extends ConsumerWidget {
  const _Side({required this.entry});

  final WeightEntry entry;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final unit = ref.watch(userProfileProvider.select((p) => p.weightUnit));
    final date = entry.date;

    return Column(
      children: [
        AspectRatio(
          aspectRatio: 3 / 4,
          child: ClipRRect(
            borderRadius: BorderRadius.circular(16),
            child: StoredPhoto(name: entry.photo!),
          ),
        ),
        const SizedBox(height: 8),
        Text(
          formatBodyWeight(entry.weightKg, unit),
          style: const TextStyle(fontSize: 18, fontWeight: FontWeight.w800),
        ),
        Text(
          '${date.day} ${AppDates.monthShort(date.month)} ${date.year}',
          style: TextStyle(
            color: Theme.of(context).colorScheme.onSurfaceVariant,
            fontSize: 12,
          ),
        ),
      ],
    );
  }
}
