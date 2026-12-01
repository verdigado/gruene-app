import 'dart:async';

import 'package:flutter/gestures.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:gruene_app/app/theme/theme.dart';
import 'package:gruene_app/app/widgets/text_input_field.dart';
import 'package:gruene_app/i18n/translations.g.dart';

/// A count with − / + buttons and the number in between, which can also be typed.
///
/// A tap on a button changes the count by 1, holding it repeats the step with increasing speed until released or a limit is reached.
///
/// [controller] holds the value as text, an empty field counts as [min].
/// [foregroundColor] colors the label and the buttons, so the counter works on light and dark backgrounds.
class CounterInput extends StatefulWidget {
  final String label;
  final TextEditingController controller;
  final int min;
  final int max;
  final Color? foregroundColor;

  const CounterInput({
    super.key,
    required this.label,
    required this.controller,
    this.min = 0,
    this.max = 999,
    this.foregroundColor,
  });

  @override
  State<CounterInput> createState() => _CounterInputState();
}

class _CounterInputState extends State<CounterInput> {
  final _focusNode = FocusNode();

  int get _value => int.tryParse(widget.controller.text) ?? widget.min;

  @override
  void initState() {
    super.initState();
    widget.controller.addListener(_onValueChanged);
    _focusNode.addListener(_selectAllOnFocus);
  }

  @override
  void didUpdateWidget(CounterInput oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.controller != widget.controller) {
      oldWidget.controller.removeListener(_onValueChanged);
      widget.controller.addListener(_onValueChanged);
    }
  }

  @override
  void dispose() {
    widget.controller.removeListener(_onValueChanged);
    _focusNode.dispose();
    super.dispose();
  }

  // rebuild, so the buttons get enabled or disabled
  void _onValueChanged() => setState(() {});

  void _selectAllOnFocus() {
    if (!_focusNode.hasFocus) return;
    widget.controller.selection = TextSelection(baseOffset: 0, extentOffset: widget.controller.text.length);
  }

  /// Changes the value by [delta] and returns whether a further step in that direction is possible.
  bool _changeValue(int delta) {
    final newValue = (_value + delta).clamp(widget.min, widget.max);
    widget.controller.text = newValue.toString();
    return delta > 0 ? newValue < widget.max : newValue > widget.min;
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final foregroundColor = widget.foregroundColor ?? theme.colorScheme.primary;
    final buttonStyle = IconButton.styleFrom(
      foregroundColor: foregroundColor,
      side: BorderSide(color: foregroundColor, width: 1.5),
      disabledForegroundColor: foregroundColor.withValues(alpha: 0.4),
    );

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(widget.label, style: theme.textTheme.labelLarge?.apply(color: foregroundColor)),
        const SizedBox(height: 6),
        Row(
          children: [
            _StepButton(
              style: buttonStyle,
              icon: Icons.remove,
              semanticLabel: t.common.counter.decrease(label: widget.label),
              enabled: _value > widget.min,
              onStep: () => _changeValue(-1),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: TextField(
                controller: widget.controller,
                focusNode: _focusNode,
                keyboardType: TextInputType.number,
                inputFormatters: [NumericRangeFormatter(min: widget.min, max: widget.max)],
                textAlign: TextAlign.center,
                style: theme.textTheme.titleLarge?.apply(color: ThemeColors.text, fontWeightDelta: 2),
                decoration: InputDecoration(
                  filled: true,
                  fillColor: theme.colorScheme.surface,
                  isDense: true,
                  contentPadding: const EdgeInsets.symmetric(horizontal: 8, vertical: 12),
                  border: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(5),
                    borderSide: BorderSide(color: ThemeColors.grey200),
                  ),
                  enabledBorder: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(5),
                    borderSide: BorderSide(color: ThemeColors.grey200),
                  ),
                ),
              ),
            ),
            const SizedBox(width: 12),
            _StepButton(
              style: buttonStyle,
              icon: Icons.add,
              semanticLabel: t.common.counter.increase(label: widget.label),
              enabled: _value < widget.max,
              onStep: () => _changeValue(1),
            ),
          ],
        ),
      ],
    );
  }
}

/// A − or + button of [CounterInput], which steps once on tap and repeatedly while held.
class _StepButton extends StatefulWidget {
  /// How long the button must be held before repeating starts.
  static const holdDelay = Duration(milliseconds: 300);
  static const startStepsPerSecond = 8.0;
  static const maxStepsPerSecond = 20.0;

  /// The time of repeating after which [maxStepsPerSecond] is reached, the speed increases linearly until then.
  static const accelerationDuration = Duration(milliseconds: 1500);

  final ButtonStyle style;
  final IconData icon;
  final String semanticLabel;
  final bool enabled;

  /// Performs one step and returns whether a further step is possible.
  final bool Function() onStep;

  const _StepButton({
    required this.style,
    required this.icon,
    required this.semanticLabel,
    required this.enabled,
    required this.onStep,
  });

  @override
  State<_StepButton> createState() => _StepButtonState();
}

class _StepButtonState extends State<_StepButton> {
  Timer? _repeatTimer;
  Duration _repeatElapsed = Duration.zero;

  @override
  void dispose() {
    _stopRepeating();
    super.dispose();
  }

  bool _step() {
    HapticFeedback.selectionClick();
    return widget.onStep();
  }

  void _startRepeating() {
    if (!widget.enabled) return;
    _repeatElapsed = Duration.zero;
    _repeat();
  }

  void _repeat() {
    if (!_step()) return _stopRepeating();
    final interval = _intervalAt(_repeatElapsed);
    _repeatTimer = Timer(interval, () {
      _repeatElapsed += interval;
      _repeat();
    });
  }

  void _stopRepeating() {
    _repeatTimer?.cancel();
    _repeatTimer = null;
  }

  static Duration _intervalAt(Duration elapsed) {
    final progress = (elapsed.inMicroseconds / _StepButton.accelerationDuration.inMicroseconds).clamp(0.0, 1.0);
    final stepsPerSecond =
        _StepButton.startStepsPerSecond + (_StepButton.maxStepsPerSecond - _StepButton.startStepsPerSecond) * progress;
    return Duration(microseconds: (Duration.microsecondsPerSecond / stepsPerSecond).round());
  }

  @override
  Widget build(BuildContext context) {
    // A long press wins the gesture arena against the tap of the button, so releasing after holding does not add another step.
    return RawGestureDetector(
      gestures: {
        LongPressGestureRecognizer: GestureRecognizerFactoryWithHandlers<LongPressGestureRecognizer>(
          () => LongPressGestureRecognizer(duration: _StepButton.holdDelay, debugOwner: this),
          (recognizer) => recognizer
            ..onLongPressStart = ((_) => _startRepeating())
            ..onLongPressEnd = ((_) => _stopRepeating())
            ..onLongPressCancel = _stopRepeating,
        ),
      },
      child: IconButton.outlined(
        style: widget.style,
        icon: Icon(widget.icon, semanticLabel: widget.semanticLabel),
        onPressed: widget.enabled ? _step : null,
      ),
    );
  }
}
