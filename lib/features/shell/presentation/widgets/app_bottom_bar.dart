import 'dart:ui' show ImageFilter;

import 'package:flutter/material.dart';

import '../../../../core/l10n/app_strings.dart';

/// Floating pill navigation: the selected tab expands and shows its label.
class AppBottomBar extends StatelessWidget {
  const AppBottomBar({super.key, required this.index, required this.onChanged});

  final int index;
  final ValueChanged<int> onChanged;

  static const List<(IconData, String)> _items = [
    (Icons.home_rounded, 'home'),
    (Icons.timer_outlined, 'timer'),
    (Icons.bar_chart_rounded, 'stats'),
    (Icons.person_outline_rounded, 'account'),
  ];

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;

    return SafeArea(
      minimum: const EdgeInsets.fromLTRB(24, 8, 24, 12),
      child: DecoratedBox(
        decoration: ShapeDecoration(
          shape: const StadiumBorder(),
          shadows: [
            BoxShadow(
              color: const Color(0xFF121212).withValues(alpha: 0.12),
              blurRadius: 20,
              offset: const Offset(0, 6),
            ),
          ],
        ),
        child: ClipRRect(
          borderRadius: BorderRadius.circular(32),
          child: BackdropFilter(
            filter: ImageFilter.blur(sigmaX: 16, sigmaY: 16),
            child: Container(
              height: 64,
              padding: const EdgeInsets.all(6),
              // Semi-transparent: what scrolls underneath stays visible.
              color: scheme.primary.withValues(alpha: 0.78),
        child: LayoutBuilder(
          builder: (context, box) {
            // The selected item counts as two units, the others as one.
            final unit = box.maxWidth / (_items.length + 1);

            return Row(
              children: [
                for (var i = 0; i < _items.length; i++)
                  _BarItem(
                    icon: _items[i].$1,
                    label: context.tr(_items[i].$2),
                    selected: i == index,
                    width: i == index ? unit * 2 : unit,
                    onTap: () => onChanged(i),
                  ),
              ],
            );
          },
        ),
            ),
          ),
        ),
      ),
    );
  }
}

class _BarItem extends StatelessWidget {
  const _BarItem({
    required this.icon,
    required this.label,
    required this.selected,
    required this.width,
    required this.onTap,
  });

  final IconData icon;
  final String label;
  final bool selected;
  final double width;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    final fg = selected ? scheme.primary : scheme.onPrimary.withValues(alpha: 0.65);

    return Semantics(
      button: true,
      selected: selected,
      label: label,
      child: GestureDetector(
        behavior: HitTestBehavior.opaque,
        onTap: onTap,
        child: AnimatedContainer(
          duration: const Duration(milliseconds: 280),
          curve: Curves.easeOutCubic,
          width: width,
          height: 52,
          decoration: ShapeDecoration(
            color: selected ? scheme.onPrimary : Colors.transparent,
            shape: const StadiumBorder(),
          ),
          child: ClipRect(
            child: Row(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Icon(icon, color: fg, size: 24),
                if (selected)
                  Flexible(
                    child: Padding(
                      padding: const EdgeInsets.only(left: 6),
                      child: Text(
                        label,
                        maxLines: 1,
                        softWrap: false,
                        overflow: TextOverflow.clip,
                        style: TextStyle(color: fg, fontWeight: FontWeight.w600),
                      ),
                    ),
                  ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
