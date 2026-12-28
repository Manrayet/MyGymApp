import 'dart:convert';
import 'dart:io';

import 'package:file_picker/file_picker.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:path_provider/path_provider.dart';

import '../../../core/l10n/app_strings.dart';
import '../../../shared/share/share_service.dart';
import '../../../shared/storage/data/photo_store.dart';
import '../../../shared/storage/domain/backup_validator.dart';
import '../../../shared/storage/domain/retention.dart';
import '../../../shared/storage/presentation/providers/photo_providers.dart';
import '../../../shared/storage/presentation/providers/storage_providers.dart';
import '../../profile/presentation/providers/profile_providers.dart';
import 'account_dialogs.dart';

void _toast(ScaffoldMessengerState messenger, String text) =>
    messenger.showSnackBar(SnackBar(content: Text(text)));

Future<void> changeAvatar(BuildContext context, WidgetRef ref) async {
  final data = ref.read(appDataProvider.notifier);
  final store = ref.read(photoStoreProvider);
  final old = ref.read(userProfileProvider).avatar;
  final messenger = ScaffoldMessenger.of(context);
  final failed = context.tr('failed');

  try {
    final picked = await pickPhoto();
    if (picked == null) return;
    final name = await store.save(picked);
    await data.updateProfile((p) => p.withAvatar(name));
    if (old != null) await store.delete(old);
  } catch (_) {
    _toast(messenger, failed);
  }
}

Future<void> removeAvatar(WidgetRef ref) async {
  final data = ref.read(appDataProvider.notifier);
  final store = ref.read(photoStoreProvider);
  final old = ref.read(userProfileProvider).avatar;
  await data.updateProfile((p) => p.withAvatar(null));
  if (old != null) await store.delete(old);
}

/// Changing the period may delete workouts: ask first.
Future<void> setRetention(BuildContext context, WidgetRef ref, int months) async {
  final data = ref.read(appDataProvider.notifier);
  final count = Retention.expiredCount(
    ref.read(appDataProvider).requireValue,
    months,
    DateTime.now(),
  );
  if (count > 0) {
    final ok = await confirmAction(
      context,
      title: context.tr('retention'),
      message: context.tr('willDelete', count),
    );
    if (!ok) return;
  }
  await data.updateProfile((p) => p.copyWith(retentionMonths: months));
  if (count > 0) await data.cleanNow();
}

Future<void> cleanNow(BuildContext context, WidgetRef ref) async {
  final data = ref.read(appDataProvider.notifier);
  final current = ref.read(appDataProvider).requireValue;
  final messenger = ScaffoldMessenger.of(context);
  final count = Retention.expiredCount(
    current,
    current.profile.retentionMonths,
    DateTime.now(),
  );
  final done = context.tr('deleted', count);
  if (count > 0) {
    final ok = await confirmAction(
      context,
      title: context.tr('cleanNow'),
      message: context.tr('willDelete', count),
    );
    if (!ok) return;
    await data.cleanNow();
  }
  _toast(messenger, done);
}

/// Writes the whole JSON (settings included) and opens the share sheet.
Future<void> exportData(BuildContext context, WidgetRef ref) async {
  final messenger = ScaffoldMessenger.of(context);
  final failed = context.tr('failed');
  final box = context.findRenderObject() as RenderBox?;
  final origin = box == null ? null : box.localToGlobal(Offset.zero) & box.size;

  try {
    final json = const JsonEncoder.withIndent('  ')
        .convert(ref.read(appDataProvider).requireValue.toJson());
    final temp = await getTemporaryDirectory();
    final day = DateTime.now().toIso8601String().substring(0, 10);
    final file = File(
      '${temp.path}${Platform.pathSeparator}mygymapp_backup_$day.json',
    );
    await file.writeAsString(json, flush: true);
    await ShareService.shareFile(
      file.path,
      mimeType: 'application/json',
      origin: origin,
    );
  } catch (_) {
    _toast(messenger, failed);
  }
}

/// Pick -> validate -> confirm -> replace. Nothing changes if any step fails.
Future<void> importData(BuildContext context, WidgetRef ref) async {
  final data = ref.read(appDataProvider.notifier);
  final messenger = ScaffoldMessenger.of(context);
  final invalid = context.tr('invalidFile');
  final failed = context.tr('failed');
  final imported = context.tr('imported');

  try {
    final picked = await FilePicker.pickFile(
      type: FileType.custom,
      allowedExtensions: ['json'],
    );
    if (picked == null) return;
    final parsed =
        BackupValidator.parse(utf8.decode(await picked.readAsBytes()));
    if (!context.mounted) return;
    final ok = await confirmAction(
      context,
      title: context.tr('import'),
      message: context.tr('importWarning', parsed.schedules.length),
    );
    if (!ok) return;
    await data.replaceAll(parsed);
    _toast(messenger, imported);
  } on FormatException {
    _toast(messenger, invalid);
  } catch (_) {
    _toast(messenger, failed);
  }
}
