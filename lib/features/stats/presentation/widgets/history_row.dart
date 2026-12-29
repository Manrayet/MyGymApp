import 'package:flutter/material.dart';

import '../../../../core/utils/haptics.dart';
import '../../../../core/widgets/popover_menu.dart';
import '../../../../core/utils/app_dates.dart';

enum _EntryAction { modify, remove }

/// One History line. Tap: show it on the chart. Long press: Modify / Remove.
class HistoryRow extends StatelessWidget {
  const HistoryRow({
    super.key,
    required this.title,
    required this.date,
    required this.selected,
    required this.onTap,
    required this.onModify,
    required this.onRemove,
    this.trailing,
  });

  final String title;
  final DateTime date;
  final bool selected;
  final VoidCallback onTap;
  final VoidCallback onModify;
  final VoidCallback onRemove;
  final Widget? trailing;

  Future<void> _menu(BuildContext context) async {
    Haptics.medium();
    final action = await showPopoverMenu<_EntryAction>(
      anchorContext: context,
      width: 200,
      entries: const [
        PopoverMenuEntry.item(
          value: _EntryAction.modify,
          icon: Icons.edit_outlined,
          label: 'Modify',
        ),
        PopoverMenuEntry.item(
          value: _EntryAction.remove,
          icon: Icons.delete_outline_rounded,
          label: 'Remove',
          destructive: true,
        ),
      ],
    );
    if (action == null || !context.mounted) return;
    action == _EntryAction.modify ? onModify() : onRemove();
  }

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    Localizations.localeOf(context); // rebuild dates on language change

    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 2),
      child: Material(
        color: Colors.transparent,
        child: InkWell(
          onTap: onTap,
          onLongPress: () => _menu(context),
          borderRadius: BorderRadius.circular(16),
          child: AnimatedContainer(
            duration: const Duration(milliseconds: 220),
            curve: Curves.easeOutCubic,
            constraints: const BoxConstraints(minHeight: 68),
            padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
            decoration: BoxDecoration(
              color: selected ? scheme.surfaceContainerHighest : null,
              borderRadius: BorderRadius.circular(16),
            ),
            child: Row(
              children: [
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        title,
                        style: const TextStyle(
                          fontSize: 17,
                          fontWeight: FontWeight.w700,
                        ),
                      ),
                      Text(
                        '${date.day} ${AppDates.monthShort(date.month)} ${date.year}',
                        style: TextStyle(
                          color: scheme.onSurfaceVariant,
                          fontSize: 13,
                        ),
                      ),
                    ],
                  ),
                ),
                if (trailing != null) trailing!,
              ],
            ),
          ),
        ),
      ),
    );
  }
}
