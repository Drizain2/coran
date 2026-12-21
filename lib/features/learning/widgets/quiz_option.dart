import 'package:material_ui/material_ui.dart';

class QuizOption extends StatelessWidget {
  final String text;
  final bool? correct; // null = pas encore répondu
  final bool picked;
  final VoidCallback onTap;
  const QuizOption(
      {super.key,
      required this.text,
      required this.correct,
      required this.picked,
      required this.onTap});

  @override
  Widget build(BuildContext context) {
    final bg = correct == null
        ? null
        : correct!
            ? Colors.green.withValues(alpha: .3)
            : picked
                ? Colors.red.withValues(alpha: .3)
                : null;
    return SizedBox(
      width: double.infinity,
      child: OutlinedButton(
        style: OutlinedButton.styleFrom(backgroundColor: bg),
        onPressed: onTap,
        child: Text(text),
      ),
    );
  }
}
