import 'package:flutter/material.dart';

typedef VoiceCallback = void Function();

class ExperienceField extends StatelessWidget {
  final TextEditingController controller;
  final String label;
  final String hint;
  final VoiceCallback? onMicPressed;

  const ExperienceField({
    Key? key,
    required this.controller,
    this.label = 'Your experience',
    this.hint = 'Spanish teacher, know a few words, A2 level or None',
    this.onMicPressed,
  }) : super(key: key);

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(label, style: Theme.of(context).textTheme.titleMedium?.copyWith(fontWeight: FontWeight.w600)),
        const SizedBox(height: 8),
        Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Expanded(
              child: TextField(
                controller: controller,
                minLines: 4,
                maxLines: 6,
                decoration: InputDecoration(
                  hintText: hint,
                  border: const OutlineInputBorder(),
                  alignLabelWithHint: true,
                ),
              ),
            ),
            const SizedBox(width: 8),
            SizedBox(
              height: 48,
              width: 48,
              child: ElevatedButton(
                style: ElevatedButton.styleFrom(
                  padding: EdgeInsets.zero,
                  backgroundColor: Theme.of(context).colorScheme.surface,
                  foregroundColor: Theme.of(context).colorScheme.onSurface,
                  shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(8)),
                ),
                onPressed: onMicPressed,
                child: const Icon(Icons.mic),
              ),
            )
          ],
        ),
      ],
    );
  }
}
