import 'dart:io';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../shared/storage/presentation/providers/photo_providers.dart';

String photoHeroTag(String entryId) => 'photo_$entryId';

/// A stored photo that fades in once decoded.
class StoredPhoto extends ConsumerWidget {
  const StoredPhoto({
    super.key,
    required this.name,
    this.fit = BoxFit.cover,
    this.cacheWidth,
  });

  final String name;
  final BoxFit fit;
  final int? cacheWidth;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final directory = ref.watch(photoDirectoryProvider).value;
    if (directory == null) return const SizedBox.expand();

    return Image.file(
      File('${directory.path}${Platform.pathSeparator}$name'),
      fit: fit,
      width: double.infinity,
      height: double.infinity,
      cacheWidth: cacheWidth,
      frameBuilder: (context, child, frame, synchronously) => synchronously
          ? child
          : AnimatedOpacity(
              opacity: frame == null ? 0 : 1,
              duration: const Duration(milliseconds: 250),
              curve: Curves.easeOutCubic,
              child: child,
            ),
      errorBuilder: (context, error, stack) => Icon(
        Icons.broken_image_outlined,
        color: Theme.of(context).colorScheme.outline,
      ),
    );
  }
}
