import 'dart:math' as math;

import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';

import '../../../../core/theme/app_surfaces.dart';
import '../../../../core/utils/app_dates.dart';
import '../../../../core/utils/format_utils.dart';
import '../../../../core/l10n/app_strings.dart';

typedef ChartPoint = ({String id, DateTime date, double value});

/// Monochrome area chart with a tooltip on the selected point. The selection is
/// owned by the parent, so the chart and the History list stay in sync.
class HistoryChart extends StatelessWidget {
  const HistoryChart({
    super.key,
    required this.points,
    required this.labelOf,
    required this.selectedId,
    required this.onSelected,
    this.emptyText = 'No data yet',
  });

  /// Oldest first.
  final List<ChartPoint> points;

  /// Tooltip text for a value.
  final String Function(double value) labelOf;

  final String? selectedId;

  /// Called on tap: the nearest point, or null when tapping it again.
  final ValueChanged<String?> onSelected;
  final String emptyText;

  static const double _height = 224;

  void _onTap(double dx, double width) {
    var best = 0;
    var bestDistance = double.infinity;
    for (var i = 0; i < points.length; i++) {
      final d = (_ChartPainter.xOf(i, points.length, width) - dx).abs();
      if (d < bestDistance) {
        best = i;
        bestDistance = d;
      }
    }
    final id = points[best].id;
    onSelected(id == selectedId ? null : id);
  }

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    final index = points.indexWhere((p) => p.id == selectedId);
    final selected = index == -1 ? null : index;
    final tooltip = selected == null ? null : labelOf(points[selected].value);

    return Container(
      padding: const EdgeInsets.fromLTRB(16, 18, 20, 14),
      decoration: BoxDecoration(
        color: scheme.cardFill,
        borderRadius: BorderRadius.circular(24),
      ),
      child: SizedBox(
        height: _height,
        child: points.isEmpty
            ? Center(
                child: Text(
                  context.tr(emptyText),
                  style: TextStyle(color: scheme.onSurfaceVariant),
                ),
              )
            : LayoutBuilder(
                builder: (context, box) => Semantics(
                  container: true,
                  label: tooltip == null ? 'Chart' : 'Selected $tooltip',
                  child: GestureDetector(
                    behavior: HitTestBehavior.opaque,
                    onTapUp: (d) => _onTap(d.localPosition.dx, box.maxWidth),
                    child: CustomPaint(
                      size: Size(box.maxWidth, _height),
                      painter: _ChartPainter(
                        points: points,
                        selected: selected,
                        tooltip: tooltip,
                        ink: scheme.onSurface,
                        muted: scheme.onSurfaceVariant,
                        bubble: scheme.inverseSurface,
                        bubbleText: scheme.onInverseSurface,
                      ),
                    ),
                  ),
                ),
              ),
      ),
    );
  }
}

class _ChartPainter extends CustomPainter {
  _ChartPainter({
    required this.points,
    required this.selected,
    required this.tooltip,
    required this.ink,
    required this.muted,
    required this.bubble,
    required this.bubbleText,
  });

  final List<ChartPoint> points;
  final int? selected;
  final String? tooltip;
  final Color ink;
  final Color muted;
  final Color bubble;
  final Color bubbleText;

  /// Month labels depend on it.
  final String language = AppDates.language;

  static const double _left = 46;
  static const double _right = 18;
  static const double _top = 36;
  static const double _bottom = 34;

  static double xOf(int i, int count, double width) {
    final plot = width - _left - _right;
    if (count == 1) return _left + plot / 2;
    return _left + plot * i / (count - 1);
  }

  TextPainter _text(String value, Color color, {double size = 11, FontWeight? weight}) {
    return TextPainter(
      text: TextSpan(
        text: value,
        style: TextStyle(color: color, fontSize: size, fontWeight: weight),
      ),
      textDirection: TextDirection.ltr,
    )..layout();
  }

  @override
  void paint(Canvas canvas, Size size) {
    final values = points.map((p) => p.value);
    final minValue = values.reduce(math.min);
    final maxValue = values.reduce(math.max);
    final span = math.max(maxValue - minValue, 10);
    final low = math.max(0, ((minValue - span * 0.3) / 5).floor() * 5).toDouble();
    final high = (((maxValue + span * 0.2) / 5).ceil() * 5).toDouble();

    final baseline = size.height - _bottom;
    final plotHeight = baseline - _top;
    double yOf(double v) => _top + plotHeight * (1 - (v - low) / (high - low));

    // Y labels.
    for (var i = 0; i <= 4; i++) {
      final v = low + (high - low) * i / 4;
      final tp = _text(formatNumber(v.roundToDouble()), muted);
      tp.paint(canvas, Offset(0, yOf(v) - tp.height / 2));
    }

    final dots = [
      for (var i = 0; i < points.length; i++)
        Offset(xOf(i, points.length, size.width), yOf(points[i].value)),
    ];

    if (dots.length > 1) {
      final line = Path()..moveTo(dots.first.dx, dots.first.dy);
      for (final dot in dots.skip(1)) {
        line.lineTo(dot.dx, dot.dy);
      }
      final area = Path.from(line)
        ..lineTo(dots.last.dx, baseline)
        ..lineTo(dots.first.dx, baseline)
        ..close();
      canvas
        ..drawPath(area, Paint()..color = ink.withValues(alpha: 0.12))
        ..drawPath(
          line,
          Paint()
            ..color = ink.withValues(alpha: 0.55)
            ..style = PaintingStyle.stroke
            ..strokeWidth = 1.5,
        );
    }

    // X labels, thinned out so they never overlap.
    final maxLabels = math.max(1, ((size.width - _left) / 52).floor());
    final step = math.max(1, (points.length / maxLabels).ceil());
    for (var i = 0; i < points.length; i += step) {
      final date = points[i].date;
      final tp = _text('${date.day} ${AppDates.monthShort(date.month)}', muted);
      final x = (dots[i].dx - tp.width / 2).clamp(0.0, size.width - tp.width);
      tp.paint(canvas, Offset(x.toDouble(), baseline + 14));
    }

    for (final dot in dots) {
      canvas.drawCircle(dot, 3.5, Paint()..color = ink);
    }

    final index = selected;
    final label = tooltip;
    if (index == null || label == null) return;

    final point = dots[index];
    canvas
      ..drawLine(
        point,
        Offset(point.dx, baseline),
        Paint()
          ..color = bubble
          ..strokeWidth = 1,
      )
      ..drawCircle(point, 5.5, Paint()..color = bubble);

    final tp = _text(label, bubbleText, size: 12, weight: FontWeight.w700);
    final width = tp.width + 18;
    final height = tp.height + 10;
    final left = (point.dx - width / 2)
        .clamp(0.0, math.max(0.0, size.width - width))
        .toDouble();
    final top = math.max(0.0, point.dy - height - 10);
    canvas.drawRRect(
      RRect.fromLTRBR(left, top, left + width, top + height, const Radius.circular(10)),
      Paint()..color = bubble,
    );
    tp.paint(canvas, Offset(left + 9, top + 5));
  }

  @override
  bool shouldRepaint(_ChartPainter old) =>
      !listEquals(old.points, points) ||
      old.language != language ||
      old.selected != selected ||
      old.tooltip != tooltip ||
      old.ink != ink ||
      old.bubble != bubble;
}
