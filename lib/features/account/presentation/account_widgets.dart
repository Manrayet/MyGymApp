import 'package:flutter/material.dart';

import '../../../core/theme/app_surfaces.dart';

/// Titled gray card with divided rows.
class AccountSection extends StatelessWidget {
  const AccountSection({super.key, required this.title, required this.children});

  final String title;
  final List<Widget> children;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;

    return Padding(
      padding: const EdgeInsets.only(top: 24),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Padding(
            padding: const EdgeInsets.only(left: 8, bottom: 8),
            child: Text(
              title,
              style: const TextStyle(fontSize: 18, fontWeight: FontWeight.w800),
            ),
          ),
          Material(
            color: scheme.cardFill,
            borderRadius: BorderRadius.circular(24),
            clipBehavior: Clip.antiAlias,
            child: Column(
              children: [
                for (var i = 0; i < children.length; i++) ...[
                  if (i > 0)
                    Divider(
                      indent: 20,
                      endIndent: 20,
                      color: scheme.outline.withValues(alpha: 0.3),
                    ),
                  children[i],
                ],
              ],
            ),
          ),
        ],
      ),
    );
  }
}

/// Tappable row: label (+ hint), current value, chevron.
class AccountRow extends StatelessWidget {
  const AccountRow({
    super.key,
    required this.label,
    required this.onTap,
    this.hint,
    this.value,
    this.icon = Icons.chevron_right_rounded,
    this.danger = false,
  });

  final String label;
  final String? hint;
  final String? value;
  final IconData icon;
  final VoidCallback? onTap;
  final bool danger;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    final muted = scheme.onSurfaceVariant;

    return ListTile(
      contentPadding: const EdgeInsets.symmetric(horizontal: 20),
      title: Text(
        label,
        style: danger ? TextStyle(color: scheme.danger) : null,
      ),
      subtitle: hint == null ? null : Text(hint!, style: TextStyle(color: muted)),
      trailing: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          if (value != null) Text(value!, style: TextStyle(color: muted)),
          const SizedBox(width: 8),
          Icon(icon, color: danger ? scheme.danger : muted),
        ],
      ),
      onTap: onTap,
    );
  }
}

/// Label with a control underneath (segmented pills).
class AccountControl extends StatelessWidget {
  const AccountControl({
    super.key,
    required this.label,
    required this.child,
  });

  final String label;
  final Widget child;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.fromLTRB(20, 14, 20, 14),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [Text(label), const SizedBox(height: 10), child],
      ),
    );
  }
}
