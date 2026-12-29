import 'package:flutter/material.dart';

import '../../../core/l10n/app_strings.dart';
import '../../../core/utils/format_utils.dart';
import '../../../core/utils/unit_converter.dart';
import '../../../core/widgets/app_dialog.dart';
import '../../profile/domain/entities/user_profile.dart';
import '../../../core/theme/app_surfaces.dart';

List<Widget> _buttons(BuildContext context, VoidCallback onOk, String okKey) => [
      TextButton(
        onPressed: () => Navigator.of(context).pop(),
        child: Text(context.tr('cancel')),
      ),
      FilledButton(
        style: FilledButton.styleFrom(minimumSize: const Size(96, 44)),
        onPressed: onOk,
        child: Text(context.tr(okKey)),
      ),
    ];

/// Localized yes/no. False when dismissed.
Future<bool> confirmAction(
  BuildContext context, {
  required String title,
  required String message,
}) async {
  final result = await showAppDialog<bool>(
    context: context,
    builder: (c) => AppDialogSurface(
      title: title,
      actions: [
        TextButton(
          onPressed: () => Navigator.of(c).pop(),
          child: Text(c.tr('cancel')),
        ),
        FilledButton(
          style: FilledButton.styleFrom(
            minimumSize: const Size(96, 44),
            backgroundColor: Theme.of(c).colorScheme.danger,
            foregroundColor: Theme.of(c).colorScheme.surface,
          ),
          onPressed: () => Navigator.of(c).pop(true),
          child: Text(c.tr('confirm')),
        ),
      ],
      child: Text(message),
    ),
  );
  return result ?? false;
}

Future<void> showInfo(
  BuildContext context, {
  required String title,
  required String message,
  Widget? action,
}) {
  return showAppDialog<void>(
    context: context,
    builder: (c) => AppDialogSurface(
      title: title,
      actions: [
        if (action != null) action,
        TextButton(
          onPressed: () => Navigator.of(c).pop(),
          child: Text(c.tr('ok')),
        ),
      ],
      child: SelectableText(message),
    ),
  );
}

Future<T?> showChoice<T>(
  BuildContext context, {
  required String title,
  required List<T> options,
  required T selected,
  required String Function(T option) labelOf,
}) {
  return showAppDialog<T>(
    context: context,
    builder: (c) => AppDialogSurface(
      title: title,
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          for (final option in options)
            ListTile(
              title: Text(labelOf(option)),
              trailing:
                  option == selected ? const Icon(Icons.check_rounded) : null,
              onTap: () => Navigator.of(c).pop(option),
            ),
        ],
      ),
    ),
  );
}

/// Nickname.
Future<String?> showNameDialog(BuildContext context, String initial) {
  return showAppDialog<String>(
    context: context,
    builder: (_) => _ValueDialog<String>(
      titleKey: 'nickname',
      initial: [initial],
      labels: const [''],
      numeric: false,
      parse: (values) => values.first.trim(),
    ),
  );
}

/// Returns kg.
Future<double?> showProfileWeightDialog(
  BuildContext context,
  double kg,
  WeightUnit unit,
) {
  final shown = formatNumber(UnitConverter.weightToDisplay(kg, unit));
  return showAppDialog<double>(
    context: context,
    builder: (_) => _ValueDialog<double>(
      titleKey: 'weight',
      initial: [shown],
      labels: [UnitConverter.weightLabel(unit)],
      numeric: true,
      parse: (values) {
        if (values.first == shown) return kg;
        final v = double.tryParse(values.first.replaceAll(',', '.'));
        if (v == null) return null;
        final result = UnitConverter.weightFromDisplay(v, unit);
        return result > 0 && result <= 500 ? result : null;
      },
    ),
  );
}

/// Returns cm. Edited as cm, or as feet + inches.
Future<double?> showHeightDialog(
  BuildContext context,
  double cm,
  HeightUnit unit,
) {
  final metric = unit == HeightUnit.cm;
  final inches = UnitConverter.cmToInch(cm).round();
  final initial =
      metric ? [formatNumber(cm)] : ['${inches ~/ 12}', '${inches % 12}'];

  return showAppDialog<double>(
    context: context,
    builder: (_) => _ValueDialog<double>(
      titleKey: 'height',
      subtitleKey: 'heightHint',
      initial: initial,
      labels: metric ? const ['cm'] : const ['ft', 'in'],
      numeric: true,
      parse: (values) {
        if (values.join('|') == initial.join('|')) return cm;
        double? result;
        if (metric) {
          result = double.tryParse(values.first.replaceAll(',', '.'));
        } else {
          final feet = int.tryParse(values[0]);
          final rest = int.tryParse(values[1].isEmpty ? '0' : values[1]);
          if (feet != null && rest != null && rest >= 0 && rest < 12) {
            result = UnitConverter.inchToCm((feet * 12 + rest).toDouble());
          }
        }
        return result != null && result >= 50 && result <= 272 ? result : null;
      },
    ),
  );
}

/// One or two text fields; [parse] returns null when the input is invalid.
class _ValueDialog<T> extends StatefulWidget {
  const _ValueDialog({
    required this.titleKey,
    this.subtitleKey,
    required this.initial,
    required this.labels,
    required this.numeric,
    required this.parse,
  });

  final String titleKey;
  final String? subtitleKey;
  final List<String> initial;
  final List<String> labels;
  final bool numeric;
  final T? Function(List<String> values) parse;

  @override
  State<_ValueDialog<T>> createState() => _ValueDialogState<T>();
}

class _ValueDialogState<T> extends State<_ValueDialog<T>> {
  late final List<TextEditingController> _fields = [
    for (final text in widget.initial) TextEditingController(text: text),
  ];
  bool _error = false;

  @override
  void dispose() {
    for (final field in _fields) {
      field.dispose();
    }
    super.dispose();
  }

  void _save() {
    final value = widget.parse([for (final f in _fields) f.text.trim()]);
    if (value == null) {
      setState(() => _error = true);
    } else {
      Navigator.of(context).pop(value);
    }
  }

  @override
  Widget build(BuildContext context) {
    final subtitle = widget.subtitleKey;

    return AppDialogSurface(
      title: context.tr(widget.titleKey),
      subtitle: subtitle == null ? null : context.tr(subtitle),
      actions: _buttons(context, _save, 'save'),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          for (var i = 0; i < _fields.length; i++) ...[
            if (i > 0) const SizedBox(width: 12),
            Expanded(
              child: TextField(
                controller: _fields[i],
                autofocus: i == 0,
                maxLength: widget.numeric ? null : 30,
                keyboardType: widget.numeric
                    ? const TextInputType.numberWithOptions(decimal: true)
                    : TextInputType.name,
                decoration: InputDecoration(
                  labelText:
                      widget.labels[i].isEmpty ? null : widget.labels[i],
                  errorText:
                      _error && i == 0 ? context.tr('invalidValue') : null,
                  counterText: '',
                ),
                onSubmitted: (_) => _save(),
              ),
            ),
          ],
        ],
      ),
    );
  }
}
