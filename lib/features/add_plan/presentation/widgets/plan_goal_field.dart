import 'package:flutter/material.dart';

typedef VoidCallback = void Function();

class PlanGoalField extends StatelessWidget {
  final TextEditingController controller;
  final String hint;
  final VoidCallback? onShuffle;
  final String label;

  const PlanGoalField({
    Key? key,
    required this.controller,
    this.hint = 'Learn Spanish...',
    this.onShuffle,
    this.label = 'Plan Goal',
  }) : super(key: key);

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(label, style: Theme.of(context).textTheme.titleMedium?.copyWith(fontWeight: FontWeight.w600)),
        const SizedBox(height: 8),
        Row(
          children: [
            Expanded(
              child: TextField(
                controller: controller,
                decoration: InputDecoration(
                  hintText: hint,
                  border: const OutlineInputBorder(),
                  isDense: true,
                ),
              ),
            ),
            const SizedBox(width: 8),
            // Shuffle button (optional)
            SizedBox(
              height: 48,
              width: 48,
              child: ElevatedButton(
                style: ElevatedButton.styleFrom(
                  padding: EdgeInsets.zero,
                  backgroundColor: Theme.of(context).colorScheme.surfaceContainerHighest,
                  foregroundColor: Theme.of(context).colorScheme.onSurfaceVariant,
                  shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(8)),
                ),
                onPressed: onShuffle,
                child: const Icon(Icons.shuffle),
              ),
            ),
          ],
        ),
      ],
    );
  }
}
