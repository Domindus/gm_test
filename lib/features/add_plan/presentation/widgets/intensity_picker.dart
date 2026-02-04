import 'package:flutter/material.dart';

class IntensityPicker extends StatelessWidget {
  final String value;
  final ValueChanged<String?> onChanged;
  final List<String> options;
  final String label;

  const IntensityPicker({
    Key? key,
    required this.value,
    required this.onChanged,
    this.options = const ['Low', 'Normal', 'High'],
    this.label = 'Plan Mode',
  }) : super(key: key);

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(label, style: Theme.of(context).textTheme.titleMedium?.copyWith(fontWeight: FontWeight.w600)),
        const SizedBox(height: 8),
        DropdownButtonFormField<String>(
          initialValue: value,
          decoration: const InputDecoration(border: OutlineInputBorder()),
          items: options.map((o) => DropdownMenuItem(value: o, child: Text(o))).toList(),
          onChanged: onChanged,
        ),
      ],
    );
  }
}
