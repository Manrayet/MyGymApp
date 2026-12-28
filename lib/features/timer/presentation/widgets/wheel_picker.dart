import 'package:flutter/material.dart';

import '../../../../core/utils/haptics.dart';
import 'time_format.dart';

/// Looping vertical wheel (00 .. count-1).
class WheelPicker extends StatefulWidget {
  const WheelPicker({
    super.key,
    required this.count,
    required this.value,
    required this.onChanged,
    this.large = false,
  });

  final int count;
  final int value;
  final ValueChanged<int> onChanged;

  /// Matches the size of the stopwatch digits.
  final bool large;

  @override
  State<WheelPicker> createState() => _WheelPickerState();
}

class _WheelPickerState extends State<WheelPicker> {
  double get _extent => widget.large ? 76 : 52;

  late final FixedExtentScrollController _controller =
      FixedExtentScrollController(initialItem: widget.value);
  late int _selected = widget.value;
  bool _jumping = false;

  @override
  void didUpdateWidget(WheelPicker oldWidget) {
    super.didUpdateWidget(oldWidget);
    // The value was changed from outside (e.g. a preset).
    if (widget.value == _selected) return;
    final delta = widget.value - _selected;
    _selected = widget.value;
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!mounted || !_controller.hasClients) return;
      _jumping = true;
      _controller.jumpToItem(_controller.selectedItem + delta);
      _jumping = false;
    });
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;

    return SizedBox(
      width: widget.large ? 116 : 96,
      height: _extent * 3,
      child: ListWheelScrollView.useDelegate(
        controller: _controller,
        itemExtent: _extent,
        diameterRatio: 2.6,
        physics: const FixedExtentScrollPhysics(),
        onSelectedItemChanged: (index) {
          if (_jumping) return;
          final value = index % widget.count;
          if (value == _selected) return;
          Haptics.selection();
          setState(() => _selected = value);
          widget.onChanged(value);
        },
        childDelegate: ListWheelChildLoopingListDelegate(
          children: [
            for (var i = 0; i < widget.count; i++)
              Center(
                child: Text(
                  i.toString().padLeft(2, '0'),
                  style: TextStyle(
                    fontSize: i == _selected
                        ? (widget.large ? 60 : 40)
                        : (widget.large ? 44 : 32),
                    fontWeight:
                        i == _selected ? FontWeight.w700 : FontWeight.w500,
                    color: i == _selected
                        ? scheme.onSurface
                        : scheme.outline.withValues(alpha: 0.6),
                    fontFeatures: tabularFigures,
                  ),
                ),
              ),
          ],
        ),
      ),
    );
  }
}
