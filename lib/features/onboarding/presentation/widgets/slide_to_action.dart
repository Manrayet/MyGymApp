import 'dart:math' as math;

import 'package:flutter/material.dart';
import '../../../../core/l10n/app_strings.dart';

/// "Slide to start" pill. Drag the thumb to the end to trigger [onCompleted].
class SlideToAction extends StatefulWidget {
  const SlideToAction({
    super.key,
    required this.label,
    required this.onCompleted,
  });

  final String label;
  final VoidCallback onCompleted;

  @override
  State<SlideToAction> createState() => _SlideToActionState();
}

class _SlideToActionState extends State<SlideToAction> {
  static const double _thumb = 52;
  static const double _pad = 6;

  double _dx = 0;
  bool _dragging = false;

  void _complete(double maxDx) {
    setState(() {
      _dragging = false;
      _dx = maxDx;
    });
    widget.onCompleted();
    // Reset once the next page has covered us (we may come back with "back").
    Future<void>.delayed(const Duration(milliseconds: 700), () {
      if (mounted) setState(() => _dx = 0);
    });
  }

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;

    return LayoutBuilder(
      builder: (context, box) {
        final maxDx = math.max(0.0, box.maxWidth - _thumb - _pad * 2);
        final progress = maxDx == 0 ? 0.0 : (_dx / maxDx).clamp(0.0, 1.0);

        return Semantics(
          button: true,
          label: widget.label,
          onTap: () => _complete(maxDx),
          child: SizedBox(
            height: _thumb + _pad * 2,
            child: Stack(
              children: [
                Positioned.fill(
                  child: DecoratedBox(
                    decoration: ShapeDecoration(
                      color: scheme.primary,
                      shape: const StadiumBorder(),
                    ),
                  ),
                ),
                Center(
                  child: Opacity(
                    opacity: 1 - progress,
                    child: Padding(
                      padding: const EdgeInsets.only(left: _thumb),
                      child: Text(
                        context.tr(widget.label),
                        style: TextStyle(
                          color: scheme.onPrimary,
                          fontWeight: FontWeight.w600,
                          fontSize: 16,
                        ),
                      ),
                    ),
                  ),
                ),
                Positioned(
                  right: 20,
                  top: 0,
                  bottom: 0,
                  child: Opacity(
                    opacity: 1 - progress,
                    child: Icon(
                      Icons.keyboard_double_arrow_right_rounded,
                      color: scheme.onPrimary.withValues(alpha: 0.5),
                    ),
                  ),
                ),
                AnimatedPositioned(
                  duration:
                      _dragging ? Duration.zero : const Duration(milliseconds: 250),
                  curve: Curves.easeOut,
                  left: _pad + _dx,
                  top: _pad,
                  child: GestureDetector(
                    onHorizontalDragStart: (_) => setState(() => _dragging = true),
                    onHorizontalDragUpdate: (d) => setState(
                      () => _dx = (_dx + d.delta.dx).clamp(0.0, maxDx),
                    ),
                    onHorizontalDragEnd: (_) {
                      if (maxDx > 0 && _dx >= maxDx * 0.85) {
                        _complete(maxDx);
                      } else {
                        setState(() {
                          _dragging = false;
                          _dx = 0;
                        });
                      }
                    },
                    child: Container(
                      width: _thumb,
                      height: _thumb,
                      decoration: BoxDecoration(
                        color: scheme.onPrimary,
                        shape: BoxShape.circle,
                      ),
                      child: Icon(Icons.chevron_right_rounded, color: scheme.primary),
                    ),
                  ),
                ),
              ],
            ),
          ),
        );
      },
    );
  }
}
