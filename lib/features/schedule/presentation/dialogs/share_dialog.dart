import 'package:flutter/material.dart';

import '../../../../core/widgets/app_dialog.dart';
import '../../../../core/l10n/app_strings.dart';
import '../../../../core/l10n/tr.dart';

enum ShareFormat { text, json }

/// Lets the user pick how to export a workout. Null if dismissed.
Future<ShareFormat?> showShareFormatDialog(BuildContext context) {
  return showAppDialog<ShareFormat>(
    context: context,
    builder: (dialogContext) => AppDialogSurface(
      title: 'Share workout',
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          _FormatTile(
            icon: Icons.notes_rounded,
            title: 'As text',
            subtitle: 'Readable list, great for chats',
            onTap: () => Navigator.of(dialogContext).pop(ShareFormat.text),
          ),
          const SizedBox(height: 8),
          _FormatTile(
            icon: Icons.data_object_rounded,
            title: 'As JSON',
            subtitle: 'Structured data',
            onTap: () => Navigator.of(dialogContext).pop(ShareFormat.json),
          ),
        ],
      ),
    ),
  );
}

class _FormatTile extends StatelessWidget {
  const _FormatTile({
    required this.icon,
    required this.title,
    required this.subtitle,
    required this.onTap,
  });

  final IconData icon;
  final String title;
  final String subtitle;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;

    return Material(
      color: scheme.surfaceContainerHighest,
      borderRadius: BorderRadius.circular(16),
      clipBehavior: Clip.antiAlias,
      child: InkWell(
        onTap: onTap,
        child: Padding(
          padding: const EdgeInsets.all(14),
          child: Row(
            children: [
              Icon(icon),
              const SizedBox(width: 14),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Tr(title, style: const TextStyle(fontWeight: FontWeight.w600)),
                    Text(
                      context.tr(subtitle),
                      style: TextStyle(color: scheme.onSurfaceVariant, fontSize: 13),
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
