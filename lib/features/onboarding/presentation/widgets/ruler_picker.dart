import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

/// Horizontally scrollable ruler. The tick under the fixed center indicator is
/// the selected value; the ruler snaps to whole values.
///
/// Tip: give it a `ValueKey` that changes with the unit, so the ruler is
/// rebuilt from scratch when the range changes.
class RulerPicker extends StatefulWidget {
  const RulerPicker({
    super.key,
    required this.min,
    required this.max,
    required this.value,
    required this.onChanged,
    this.tickSpacing = 10,
    this.labelEvery = 10,
    this.labelBuilder,
  });

  final int min;
  final int max;
  final int value;
  final ValueChanged<int> onChanged;
  final double tickSpacing;

  /// Must be even (a mid-size tick is drawn every `labelEvery / 2`).
  final int labelEvery;

  /// Custom text for major ticks (e.g. feet marks). Defaults to the number.
  final String Function(int value)? labelBuilder;

  @override
  State<RulerPicker> createState() => _RulerPickerState();
}

class _RulerPickerState extends State<RulerPicker> {
  static const double _height = 76;

  late final ScrollController _controller;
  late int _current;
  bool _programmatic = false;

  int _clamp(int v) => v < widget.min ? widget.min : (v > widget.max ? widget.max : v);

  double _offsetFor(int v) => (v - widget.min) * widget.tickSpacing;

  int _valueFor(double pixels) =>
      _clamp(widget.min + (pixels / widget.tickSpacing).round());

  @override
  void initState() {
    super.initState();
    _current = _clamp(widget.value);
    _controller = ScrollController(initialScrollOffset: _offsetFor(_current));
  }

  @override
  void didUpdateWidget(RulerPicker oldWidget) {
    super.didUpdateWidget(oldWidget);
    final v = _clamp(widget.value);
    if (oldWidget.min != widget.min || oldWidget.max != widget.max || v != _current) {
      _current = v;
      WidgetsBinding.instance.addPostFrameCallback((_) {
        if (!mounted || !_controller.hasClients) return;
        _programmatic = true;
        _controller.jumpTo(_offsetFor(_current));
        _programmatic = false;
      });
    }
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  bool _onScroll(ScrollNotification n) {
    if (_programmatic || n.depth != 0) return false;

    if (n is ScrollUpdateNotification) {
      final v = _valueFor(n.metrics.pixels);
      if (v != _current) {
        _current = v;
        HapticFeedback.selectionClick();
        widget.onChanged(v);
      }
    } else if (n is ScrollEndNotification && _controller.hasClients) {
      final target = _offsetFor(_valueFor(n.metrics.pixels));
      if ((n.metrics.pixels - target).abs() > 0.5) {
        _controller.animateTo(
          target,
          duration: const Duration(milliseconds: 160),
          curve: Curves.easeOut,
        );
      }
    }
    return false;
  }

  void _nudge(int delta) {
    if (!_controller.hasClients) return;
    _controller.animateTo(
      _offsetFor(_clamp(_current + delta)),
      duration: const Duration(milliseconds: 150),
      curve: Curves.easeOut,
    );
  }

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;

    return Semantics(
      slider: true,
      value: '$_current',
      onIncrease: () => _nudge(1),
      onDecrease: () => _nudge(-1),
      child: SizedBox(
        height: _height,
        child: LayoutBuilder(
          builder: (context, box) {
            final width = box.maxWidth;
            final contentWidth =
                (widget.max - widget.min) * widget.tickSpacing + width;

            return Stack(
              alignment: Alignment.bottomCenter,
              children: [
                ShaderMask(
                  blendMode: BlendMode.dstIn,
                  shaderCallback: (rect) => const LinearGradient(
                    colors: [
                      Colors.transparent,
                      Colors.white,
                      Colors.white,
                      Colors.transparent,
                    ],
                    stops: [0, 0.18, 0.82, 1],
                  ).createShader(rect),
                  child: NotificationListener<ScrollNotification>(
                    onNotification: _onScroll,
                    child: SingleChildScrollView(
                      controller: _controller,
                      scrollDirection: Axis.horizontal,
                      physics: const ClampingScrollPhysics(),
                      child: CustomPaint(
                        size: Size(contentWidth, _height),
                        painter: _RulerPainter(
                          min: widget.min,
                          max: widget.max,
                          spacing: widget.tickSpacing,
                          padding: width / 2,
                          labelEvery: widget.labelEvery,
                          labelBuilder: widget.labelBuilder,
                          tickColor: scheme.onSurface.withValues(alpha: 0.55),
                          labelColor: scheme.onSurfaceVariant,
                        ),
                      ),
                    ),
                  ),
                ),
                IgnorePointer(
                  child: Container(
                    width: 3,
                    height: 44,
                    decoration: BoxDecoration(
                      color: scheme.onSurface,
                      borderRadius: BorderRadius.circular(2),
                    ),
                  ),
                ),
              ],
            );
          },
        ),
      ),
    );
  }
}

class _RulerPainter extends CustomPainter {
  _RulerPainter({
    required this.min,
    required this.max,
    required this.spacing,
    required this.padding,
    required this.labelEvery,
    required this.labelBuilder,
    required this.tickColor,
    required this.labelColor,
  });

  final int min;
  final int max;
  final double spacing;
  final double padding;
  final int labelEvery;
  final String Function(int value)? labelBuilder;
  final Color tickColor;
  final Color labelColor;

  @override
  void paint(Canvas canvas, Size size) {
    final paint = Paint()
      ..color = tickColor
      ..strokeWidth = 1.5
      ..strokeCap = StrokeCap.round;
    final base = size.height;
    final half = labelEvery ~/ 2;

    for (var v = min; v <= max; v++) {
      final x = padding + (v - min) * spacing;
      final isMajor = v % labelEvery == 0;
      final isMid = half > 0 && v % half == 0;
      final h = isMajor ? 26.0 : (isMid ? 20.0 : 12.0);

      canvas.drawLine(Offset(x, base), Offset(x, base - h), paint);

      if (isMajor) {
        final tp = TextPainter(
          text: TextSpan(
            text: labelBuilder?.call(v) ?? '$v',
            style: TextStyle(color: labelColor, fontSize: 14),
          ),
          textDirection: TextDirection.ltr,
        )..layout();
        tp.paint(canvas, Offset(x - tp.width / 2, base - h - tp.height - 6));
      }
    }
  }

  @override
  bool shouldRepaint(_RulerPainter old) =>
      old.min != min ||
      old.max != max ||
      old.spacing != spacing ||
      old.padding != padding ||
      old.labelEvery != labelEvery ||
      old.labelBuilder != labelBuilder ||
      old.tickColor != tickColor ||
      old.labelColor != labelColor;
}
