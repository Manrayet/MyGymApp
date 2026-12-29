import 'dart:math' as math;

import 'package:flutter/material.dart';
import '../l10n/app_strings.dart';
import '../theme/app_surfaces.dart';

/// Graphite shadow color (never pure black).
const Color _shadow = Color(0xFF121212);

/// One row of a [showPopoverMenu] menu.
class PopoverMenuEntry<T> {
  const PopoverMenuEntry.item({
    required T this.value,
    required IconData this.icon,
    required String this.label,
    this.destructive = false,
  }) : isDivider = false;

  const PopoverMenuEntry.divider()
      : value = null,
        icon = null,
        label = null,
        destructive = false,
        isDivider = true;

  final T? value;
  final IconData? icon;
  final String? label;
  final bool isDivider;

  /// Drawn in red (delete / remove).
  final bool destructive;
}

/// Opens a menu anchored to the widget owning [anchorContext].
///
/// * Appears with a soft fade + scale + slide (easeOutCubic) that grows from
///   the anchor; closes with the reverse animation (easeInCubic).
/// * Items fade in one after the other.
/// * Tapping anywhere outside dismisses it (returns null).
/// * Opens below the anchor, or above it when there is no room.
Future<T?> showPopoverMenu<T>({
  required BuildContext anchorContext,
  required List<PopoverMenuEntry<T>> entries,
  double width = 248,
}) {
  final box = anchorContext.findRenderObject() as RenderBox;
  final anchor = box.localToGlobal(Offset.zero) & box.size;
  final media = MediaQuery.of(anchorContext);
  final screen = media.size;

  const margin = 16.0;
  const gap = 6.0;

  final estimatedHeight = entries.fold<double>(
    16,
    (h, e) => h + (e.isDivider ? 9 : 48),
  );
  final spaceBelow =
      screen.height - media.viewPadding.bottom - anchor.bottom - gap - margin;
  final openBelow = spaceBelow >= estimatedHeight;

  final left = (anchor.right - width)
      .clamp(margin, math.max(margin, screen.width - width - margin))
      .toDouble();
  final originX =
      (((anchor.center.dx - left) / width) * 2 - 1).clamp(-1.0, 1.0).toDouble();

  return showGeneralDialog<T>(
    context: anchorContext,
    barrierDismissible: true,
    barrierLabel: anchorContext.tr('Close menu'),
    barrierColor: Colors.transparent,
    transitionDuration: const Duration(milliseconds: 260),
    // The page animates itself, so no extra route transition.
    transitionBuilder: (context, animation, secondaryAnimation, child) => child,
    pageBuilder: (context, animation, secondaryAnimation) => _PopoverPage<T>(
      animation: animation,
      entries: entries,
      width: width,
      left: left,
      top: openBelow ? anchor.bottom + gap : null,
      bottom: openBelow ? null : screen.height - anchor.top + gap,
      origin: Alignment(originX, openBelow ? -1 : 1),
      slideFrom: Offset(0, openBelow ? -0.04 : 0.04),
    ),
  );
}

class _PopoverPage<T> extends StatefulWidget {
  const _PopoverPage({
    required this.animation,
    required this.entries,
    required this.width,
    required this.left,
    required this.top,
    required this.bottom,
    required this.origin,
    required this.slideFrom,
  });

  final Animation<double> animation;
  final List<PopoverMenuEntry<T>> entries;
  final double width;
  final double left;
  final double? top;
  final double? bottom;
  final Alignment origin;
  final Offset slideFrom;

  @override
  State<_PopoverPage<T>> createState() => _PopoverPageState<T>();
}

class _PopoverPageState<T> extends State<_PopoverPage<T>> {
  late final CurvedAnimation _curve = CurvedAnimation(
    parent: widget.animation,
    curve: Curves.easeOutCubic,
    reverseCurve: Curves.easeInCubic,
  );

  late final List<CurvedAnimation> _itemCurves = [
    for (var i = 0; i < widget.entries.length; i++)
      CurvedAnimation(
        parent: widget.animation,
        curve: Interval(
          math.min(0.12 + i * 0.07, 0.6),
          1,
          curve: Curves.easeOut,
        ),
      ),
  ];

  @override
  void dispose() {
    _curve.dispose();
    for (final c in _itemCurves) {
      c.dispose();
    }
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;

    final surface = Material(
      color: scheme.surface,
      elevation: 14,
      shadowColor: _shadow.withValues(alpha: 0.35),
      surfaceTintColor: Colors.transparent,
      clipBehavior: Clip.antiAlias,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(20),
        side: BorderSide(color: scheme.outlineVariant),
      ),
      child: Padding(
        padding: const EdgeInsets.symmetric(vertical: 8),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            for (var i = 0; i < widget.entries.length; i++)
              FadeTransition(
                opacity: _itemCurves[i],
                child: _buildEntry(context, widget.entries[i]),
              ),
          ],
        ),
      ),
    );

    return Stack(
      children: [
        Positioned(
          left: widget.left,
          top: widget.top,
          bottom: widget.bottom,
          width: widget.width,
          child: FadeTransition(
            opacity: _curve,
            child: SlideTransition(
              position: Tween<Offset>(begin: widget.slideFrom, end: Offset.zero)
                  .animate(_curve),
              child: ScaleTransition(
                alignment: widget.origin,
                scale: Tween<double>(begin: 0.85, end: 1).animate(_curve),
                child: surface,
              ),
            ),
          ),
        ),
      ],
    );
  }

  Widget _buildEntry(BuildContext context, PopoverMenuEntry<T> entry) {
    final scheme = Theme.of(context).colorScheme;

    if (entry.isDivider) {
      return Divider(
        height: 9,
        thickness: 1,
        indent: 12,
        endIndent: 12,
        color: scheme.outlineVariant,
      );
    }

    return InkWell(
      onTap: () => Navigator.of(context).pop(entry.value),
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
        child: Row(
          children: [
            Icon(
              entry.icon,
              size: 20,
              color: entry.destructive ? scheme.danger : scheme.onSurface,
            ),
            const SizedBox(width: 12),
            Expanded(
              child: Text(
                context.tr(entry.label!),
                style: TextStyle(
                  fontWeight: FontWeight.w500,
                  fontSize: 15,
                  color: entry.destructive ? scheme.danger : null,
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
