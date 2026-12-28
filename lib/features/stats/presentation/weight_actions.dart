import 'dart:io';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/utils/id_generator.dart';
import '../../../core/widgets/app_dialog.dart';
import '../../../shared/storage/presentation/providers/photo_providers.dart';
import '../../../shared/storage/presentation/providers/storage_providers.dart';
import '../../profile/presentation/providers/profile_providers.dart';
import '../../records/domain/entities/weight_entry.dart';
import 'dialogs/stats_dialogs.dart';

/// Add ([initial] == null) or modify a weight entry, including its photo.
/// Files are only written when the user presses Save.
Future<void> editWeight(
  BuildContext context,
  WidgetRef ref, {
  WeightEntry? initial,
}) async {
  final profile = ref.read(userProfileProvider);
  final data = ref.read(appDataProvider.notifier);
  final store = ref.read(photoStoreProvider);
  final directory = ref.read(photoDirectoryProvider).value;
  final oldPhoto = initial?.photo;

  final result = await showWeightDialog(
    context,
    profile.weightUnit,
    heightUnit: profile.heightUnit,
    initial: initial,
    existingPhoto: oldPhoto == null || directory == null
        ? null
        : File('${directory.path}${Platform.pathSeparator}$oldPhoto'),
  );
  if (result == null) return;

  var photo = result.removePhoto ? null : oldPhoto;
  final picked = result.newPhoto;
  if (picked != null) photo = await store.save(picked);

  await data.upsertWeight(
    WeightEntry(
      id: initial?.id ?? generateId(),
      weightKg: result.weightKg,
      date: result.date,
      photo: photo,
      heightCm: result.heightCm,
    ),
  );
  if (oldPhoto != null && oldPhoto != photo) await store.delete(oldPhoto);
}

Future<void> removeWeight(
  BuildContext context,
  WidgetRef ref,
  WeightEntry entry,
) async {
  final data = ref.read(appDataProvider.notifier);
  final store = ref.read(photoStoreProvider);
  final confirmed = await showConfirmDialog(
    context,
    title: 'Remove weight?',
    message: 'Its photo, if any, will be deleted too.',
    confirmLabel: 'Remove',
  );
  if (!confirmed) return;
  await data.deleteWeight(entry.id);
  final photo = entry.photo;
  if (photo != null) await store.delete(photo);
}
