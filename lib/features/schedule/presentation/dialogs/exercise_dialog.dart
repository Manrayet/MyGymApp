import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../core/utils/format_utils.dart';
import '../../../../core/utils/id_generator.dart';
import '../../../../core/utils/unit_converter.dart';
import '../../../../core/widgets/app_dialog.dart';
import '../../../profile/domain/entities/user_profile.dart';
import '../../../profile/presentation/providers/profile_providers.dart';
import '../../domain/entities/exercise_item.dart';
import '../providers/schedule_actions.dart';
import '../../../../core/l10n/app_strings.dart';
import '../../../../core/theme/app_surfaces.dart';
import '../../../../core/l10n/tr.dart';

/// Quick edit (or creation) of an exercise: name, sets, reps and load.
Future<void> showExerciseDialog(
  BuildContext context,
  WidgetRef ref, {
  required String scheduleId,
  ExerciseItem? exercise,
}) {
  final unit = ref.read(userProfileProvider).weightUnit;
  final actions = ref.read(scheduleActionsProvider);

  return showAppDialog<void>(
    context: context,
    builder: (_) => _ExerciseDialog(
      initial: exercise,
      unit: unit,
      onSave: (item) => actions.saveExercise(scheduleId, item),
      onDelete: exercise == null
          ? null
          : () => actions.deleteExercise(scheduleId, exercise.id),
    ),
  );
}

class _ExerciseDialog extends StatefulWidget {
  const _ExerciseDialog({
    required this.initial,
    required this.unit,
    required this.onSave,
    required this.onDelete,
  });

  final ExerciseItem? initial;
  final WeightUnit unit;
  final Future<void> Function(ExerciseItem item) onSave;
  final Future<void> Function()? onDelete;

  @override
  State<_ExerciseDialog> createState() => _ExerciseDialogState();
}

class _ExerciseDialogState extends State<_ExerciseDialog> {
  late final TextEditingController _name;
  late final TextEditingController _sets;
  late final TextEditingController _reps;
  late final TextEditingController _load;
  bool _nameError = false;

  @override
  void initState() {
    super.initState();
    final e = widget.initial;
    _name = TextEditingController(text: e?.name ?? '');
    _sets = TextEditingController(text: '${e?.sets ?? 3}');
    _reps = TextEditingController(text: '${e?.reps ?? 10}');
    _load = TextEditingController(
      text: formatNumber(
        UnitConverter.weightToDisplay(e?.weightKg ?? 0, widget.unit),
      ),
    );
  }

  @override
  void dispose() {
    _name.dispose();
    _sets.dispose();
    _reps.dispose();
    _load.dispose();
    super.dispose();
  }

  void _save() {
    final name = _name.text.trim();
    if (name.isEmpty) {
      setState(() => _nameError = true);
      return;
    }
    final initial = widget.initial;
    final sets = (int.tryParse(_sets.text.trim()) ?? initial?.sets ?? 3)
        .clamp(1, 99)
        .toInt();
    final reps = (int.tryParse(_reps.text.trim()) ?? initial?.reps ?? 10)
        .clamp(1, 999)
        .toInt();
    final loadDisplay =
        double.tryParse(_load.text.trim().replaceAll(',', '.')) ?? 0;
    final loadKg = UnitConverter.weightFromDisplay(
      loadDisplay < 0 ? 0 : loadDisplay,
      widget.unit,
    );

    widget.onSave(
      (initial ?? ExerciseItem(id: generateId(), name: name)).copyWith(
        name: name,
        sets: sets,
        reps: reps,
        weightKg: loadKg,
      ),
    );
    Navigator.of(context).pop();
  }

  @override
  Widget build(BuildContext context) {
    final isEditing = widget.initial != null;

    return AppDialogSurface(
      title: isEditing ? 'Edit exercise' : 'Add exercise',
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          TextField(
            controller: _name,
            autofocus: !isEditing,
            textCapitalization: TextCapitalization.sentences,
            textInputAction: TextInputAction.next,
            onChanged: (_) {
              if (_nameError) setState(() => _nameError = false);
            },
            decoration: InputDecoration(
              labelText: context.tr('Name'),
              errorText: _nameError ? context.tr('Enter a name') : null,
            ),
          ),
          const SizedBox(height: 12),
          Row(
            children: [
              Expanded(
                child: TextField(
                  controller: _sets,
                  keyboardType: TextInputType.number,
                  inputFormatters: [FilteringTextInputFormatter.digitsOnly],
                  decoration: InputDecoration(labelText: context.tr('Sets')),
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: TextField(
                  controller: _reps,
                  keyboardType: TextInputType.number,
                  inputFormatters: [FilteringTextInputFormatter.digitsOnly],
                  decoration: InputDecoration(labelText: context.tr('Reps')),
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: TextField(
                  controller: _load,
                  keyboardType:
                      const TextInputType.numberWithOptions(decimal: true),
                  inputFormatters: [
                    FilteringTextInputFormatter.allow(RegExp(r'[0-9.,]')),
                  ],
                  decoration: InputDecoration(
                    labelText: UnitConverter.weightLabel(widget.unit),
                  ),
                ),
              ),
            ],
          ),
        ],
      ),
      actions: [
        if (widget.onDelete != null)
          TextButton.icon(
            style: TextButton.styleFrom(
              foregroundColor: Theme.of(context).colorScheme.danger,
            ),
            onPressed: () {
              widget.onDelete!();
              Navigator.of(context).pop();
            },
            icon: const Icon(Icons.delete_outline_rounded, size: 18),
            label: const Tr('Delete'),
          ),
        TextButton(
          onPressed: () => Navigator.of(context).pop(),
          child: const Tr('Cancel'),
        ),
        FilledButton(
          style: FilledButton.styleFrom(minimumSize: const Size(96, 44)),
          onPressed: _save,
          child: const Tr('Save'),
        ),
      ],
    );
  }
}
