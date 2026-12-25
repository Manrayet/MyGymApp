import 'dart:io';

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../../../../core/utils/app_dates.dart';
import '../../../../core/utils/format_utils.dart';
import '../../../../core/utils/unit_converter.dart';
import '../../../../core/widgets/app_dialog.dart';
import '../../../../shared/storage/data/photo_store.dart';
import '../../../profile/domain/entities/user_profile.dart';
import '../../../records/domain/entities/personal_record.dart';
import '../../../records/domain/entities/weight_entry.dart';

typedef WeightResult = ({
  double weightKg,
  DateTime date,
  PickedPhoto? newPhoto,
  bool removePhoto,
});

typedef RecordResult = ({double weightKg, int reps, DateTime date});

/// Add ([initial] == null) or modify a body weight entry.
Future<WeightResult?> showWeightDialog(
  BuildContext context,
  WeightUnit unit, {
  WeightEntry? initial,
  File? existingPhoto,
}) {
  return showAppDialog<WeightResult>(
    context: context,
    builder: (_) => _WeightDialog(
      unit: unit,
      initial: initial,
      existingPhoto: existingPhoto,
    ),
  );
}

/// Add ([initial] == null) or modify an exercise record.
Future<RecordResult?> showRecordDialog(
  BuildContext context,
  WeightUnit unit, {
  PersonalRecord? initial,
}) {
  return showAppDialog<RecordResult>(
    context: context,
    builder: (_) => _RecordDialog(unit: unit, initial: initial),
  );
}

Future<String?> showExerciseNameDialog(BuildContext context) {
  return showAppDialog<String>(
    context: context,
    builder: (_) => const _NameDialog(),
  );
}

double? _parse(String text) => double.tryParse(text.trim().replaceAll(',', '.'));

final List<TextInputFormatter> _decimal = [
  FilteringTextInputFormatter.allow(RegExp(r'[0-9.,]')),
];

List<Widget> _actions(BuildContext context, VoidCallback onSave) => [
      TextButton(
        onPressed: () => Navigator.of(context).pop(),
        child: const Text('Cancel'),
      ),
      FilledButton(
        style: FilledButton.styleFrom(minimumSize: const Size(96, 44)),
        onPressed: onSave,
        child: const Text('Save'),
      ),
    ];

/// Date selector (default today); the time of day is preserved.
class _DateField extends StatelessWidget {
  const _DateField({required this.date, required this.onChanged});

  final DateTime date;
  final ValueChanged<DateTime> onChanged;

  Future<void> _pick(BuildContext context) async {
    final now = DateTime.now();
    final picked = await showDatePicker(
      context: context,
      initialDate: date.isAfter(now) ? now : date,
      firstDate: DateTime(2000),
      lastDate: now,
    );
    if (picked == null) return;
    onChanged(
      DateTime(picked.year, picked.month, picked.day, date.hour, date.minute,
          date.second),
    );
  }

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      width: double.infinity,
      child: OutlinedButton.icon(
        onPressed: () => _pick(context),
        icon: const Icon(Icons.calendar_today_rounded, size: 18),
        label: Text(AppDates.full(date)),
      ),
    );
  }
}

class _WeightDialog extends StatefulWidget {
  const _WeightDialog({
    required this.unit,
    required this.initial,
    required this.existingPhoto,
  });

  final WeightUnit unit;
  final WeightEntry? initial;
  final File? existingPhoto;

  @override
  State<_WeightDialog> createState() => _WeightDialogState();
}

class _WeightDialogState extends State<_WeightDialog> {
  late final String _initialWeight = widget.initial == null
      ? ''
      : formatNumber(
          UnitConverter.weightToDisplay(widget.initial!.weightKg, widget.unit),
        );
  late final _weight = TextEditingController(text: _initialWeight);
  late DateTime _date = widget.initial?.date ?? DateTime.now();
  PickedPhoto? _newPhoto;
  bool _removed = false;
  bool _picking = false;
  String? _photoError;
  bool _error = false;

  @override
  void dispose() {
    _weight.dispose();
    super.dispose();
  }

  bool get _hasPhoto =>
      _newPhoto != null || (widget.initial?.photo != null && !_removed);

  Future<void> _pickPhoto() async {
    if (_picking) return;
    setState(() {
      _picking = true;
      _photoError = null;
    });
    try {
      final photo = await pickPhoto();
      if (!mounted) return;
      if (photo != null) {
        setState(() {
          _newPhoto = photo;
          _removed = false;
        });
      }
    } catch (_) {
      if (mounted) setState(() => _photoError = 'Could not open that photo');
    } finally {
      if (mounted) setState(() => _picking = false);
    }
  }

  void _save() {
    final value = _parse(_weight.text);
    final initial = widget.initial;
    final kg = initial != null && _weight.text == _initialWeight
        ? initial.weightKg
        : value == null
            ? null
            : UnitConverter.weightFromDisplay(value, widget.unit);
    if (kg == null || kg <= 0 || kg > 500) {
      setState(() => _error = true);
      return;
    }
    Navigator.of(context).pop(
      (weightKg: kg, date: _date, newPhoto: _newPhoto, removePhoto: _removed),
    );
  }

  Widget _preview() {
    final bytes = _newPhoto?.bytes;
    if (bytes != null) return Image.memory(bytes, fit: BoxFit.cover);
    final file = widget.existingPhoto;
    if (file != null) {
      return Image.file(
        file,
        fit: BoxFit.cover,
        errorBuilder: (_, __, ___) => const Icon(Icons.image_outlined),
      );
    }
    return const Icon(Icons.image_outlined);
  }

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;

    return AppDialogSurface(
      title: widget.initial == null ? 'Add weight' : 'Modify weight',
      actions: _actions(context, _save),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          TextField(
            controller: _weight,
            autofocus: widget.initial == null,
            keyboardType: const TextInputType.numberWithOptions(decimal: true),
            inputFormatters: _decimal,
            onChanged: (_) {
              if (_error) setState(() => _error = false);
            },
            decoration: InputDecoration(
              labelText: 'Weight (${UnitConverter.weightLabel(widget.unit)})',
              errorText: _error ? 'Enter a valid weight' : null,
            ),
          ),
          const SizedBox(height: 12),
          _DateField(
            date: _date,
            onChanged: (d) => setState(() => _date = d),
          ),
          const SizedBox(height: 12),
          Row(
            children: [
              if (_hasPhoto) ...[
                ClipRRect(
                  borderRadius: BorderRadius.circular(12),
                  child: SizedBox.square(dimension: 52, child: _preview()),
                ),
                const SizedBox(width: 12),
              ],
              Expanded(
                child: OutlinedButton(
                  onPressed: _picking ? null : _pickPhoto,
                  child: Text(
                    _hasPhoto ? 'Replace photo' : 'Upload photo (optional)',
                    textAlign: TextAlign.center,
                  ),
                ),
              ),
              if (_hasPhoto)
                IconButton(
                  tooltip: 'Remove photo',
                  onPressed: () => setState(() {
                    _newPhoto = null;
                    _removed = true;
                  }),
                  icon: const Icon(Icons.close_rounded),
                ),
            ],
          ),
          if (_photoError != null)
            Padding(
              padding: const EdgeInsets.only(top: 8),
              child: Text(
                _photoError!,
                style: TextStyle(color: scheme.onSurfaceVariant),
              ),
            ),
        ],
      ),
    );
  }
}

class _RecordDialog extends StatefulWidget {
  const _RecordDialog({required this.unit, required this.initial});

  final WeightUnit unit;
  final PersonalRecord? initial;

  @override
  State<_RecordDialog> createState() => _RecordDialogState();
}

class _RecordDialogState extends State<_RecordDialog> {
  late final String _initialWeight = widget.initial == null
      ? ''
      : formatNumber(
          UnitConverter.weightToDisplay(widget.initial!.weightKg, widget.unit),
        );
  late final _weight = TextEditingController(text: _initialWeight);
  late final _reps =
      TextEditingController(text: widget.initial?.reps.toString() ?? '');
  late DateTime _date = widget.initial?.date ?? DateTime.now();
  bool _error = false;

  @override
  void dispose() {
    _weight.dispose();
    _reps.dispose();
    super.dispose();
  }

  void _save() {
    final value = _parse(_weight.text);
    final reps = int.tryParse(_reps.text);
    if (value == null || value < 0 || reps == null || reps < 1 || reps > 999) {
      setState(() => _error = true);
      return;
    }
    // Untouched weight: keep the stored kg (no rounding drift with lbs).
    final initial = widget.initial;
    final kg = initial != null && _weight.text == _initialWeight
        ? initial.weightKg
        : UnitConverter.weightFromDisplay(value, widget.unit);
    Navigator.of(context).pop((weightKg: kg, reps: reps, date: _date));
  }

  @override
  Widget build(BuildContext context) {
    return AppDialogSurface(
      title: widget.initial == null ? 'Add record' : 'Modify record',
      actions: _actions(context, _save),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          TextField(
            controller: _weight,
            autofocus: widget.initial == null,
            keyboardType: const TextInputType.numberWithOptions(decimal: true),
            inputFormatters: _decimal,
            decoration: InputDecoration(
              labelText: 'Weight (${UnitConverter.weightLabel(widget.unit)})',
            ),
          ),
          const SizedBox(height: 12),
          TextField(
            controller: _reps,
            keyboardType: TextInputType.number,
            inputFormatters: [FilteringTextInputFormatter.digitsOnly],
            decoration: InputDecoration(
              labelText: 'Reps',
              errorText: _error ? 'Check weight and reps' : null,
            ),
          ),
          const SizedBox(height: 12),
          _DateField(
            date: _date,
            onChanged: (d) => setState(() => _date = d),
          ),
        ],
      ),
    );
  }
}

class _NameDialog extends StatefulWidget {
  const _NameDialog();

  @override
  State<_NameDialog> createState() => _NameDialogState();
}

class _NameDialogState extends State<_NameDialog> {
  final _name = TextEditingController();

  @override
  void dispose() {
    _name.dispose();
    super.dispose();
  }

  void _save() {
    final name = _name.text.trim();
    if (name.isNotEmpty) Navigator.of(context).pop(name);
  }

  @override
  Widget build(BuildContext context) {
    return AppDialogSurface(
      title: 'Add an exercise',
      actions: _actions(context, _save),
      child: TextField(
        controller: _name,
        autofocus: true,
        textCapitalization: TextCapitalization.words,
        onSubmitted: (_) => _save(),
        decoration: const InputDecoration(labelText: 'Name'),
      ),
    );
  }
}
