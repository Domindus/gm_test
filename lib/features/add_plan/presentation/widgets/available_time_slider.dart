import 'dart:ui';
import 'package:flutter/material.dart';

class AvailableTimeSlider extends StatelessWidget {
  final double value;
  final ValueChanged<double> onChanged;
  final String label;
  final int divisions;

  final Color startColor;
  final Color endColor;

  final double minFontSize;
  final double maxFontSize;

  final double? percentBoxHeight;

  static const double minPercentage = 15.0;
  static const double maxPercentage = 85.0;
  static const int defaultDivisions = 70;

  const AvailableTimeSlider({
    super.key,
    required this.value,
    required this.onChanged,
    this.label = 'Available Time',
    this.divisions = defaultDivisions,
    this.startColor = const Color(0xFF00A4FF),
    this.endColor = const Color(0xFF0C4DAD),
    this.minFontSize = 16,
    this.maxFontSize = 24,
    this.percentBoxHeight,
  });

  Color _gradientColor(double v) {
    final t = ((v - minPercentage) / (maxPercentage - minPercentage)).clamp(0.0, 1.0);
    return Color.lerp(startColor, endColor, t)!;
  }

  double _percentageTextSize(int percent) {
    final t = ((percent - minPercentage) / (maxPercentage - minPercentage)).clamp(0.0, 1.0);
    return lerpDouble(minFontSize, maxFontSize, t)!;
  }

  @override
  Widget build(BuildContext context) {
    final percent = value.toInt().clamp(minPercentage.toInt(), maxPercentage.toInt());
    final color = _gradientColor(value);

    final boxHeight = percentBoxHeight ?? (maxFontSize + 4);

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(children: [
          Icon(Icons.tune, size: 18, color: Theme.of(context).colorScheme.primary),
          const SizedBox(width: 8),
          Text(
            label,
            style: Theme.of(context).textTheme.titleMedium?.copyWith(fontWeight: FontWeight.w600),
          ),
        ]),
        const SizedBox(height: 8),
        Row(
          children: [
            Expanded(
              child: Text(
                'Percentage of free time for this plan:',
                style: Theme.of(context).textTheme.bodyMedium?.copyWith(fontWeight: FontWeight.w600),
              ),
            ),
            SizedBox(
              height: boxHeight,
              child: Align(
                alignment: Alignment.center,
                child: Text(
                  '$percent%',
                  style: TextStyle(
                    fontWeight: FontWeight.w700,
                    color: color,
                    fontSize: _percentageTextSize(percent),
                  ),
                ),
              ),
            ),
          ],
        ),
        SliderTheme(
          data: SliderTheme.of(context).copyWith(
            tickMarkShape: SliderTickMarkShape.noTickMark,
            trackHeight: 6.0,
            thumbShape: const RoundSliderThumbShape(enabledThumbRadius: 12.0),
            overlayShape: const RoundSliderOverlayShape(overlayRadius: 24.0),
          ),
          child: Slider(
            min: minPercentage,
            max: maxPercentage,
            divisions: divisions,
            value: value.clamp(minPercentage, maxPercentage),
            onChanged: onChanged,
            activeColor: color,
          ),
        ),
      ],
    );
  }
}