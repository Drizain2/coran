import 'package:material_ui/material_ui.dart';

class RetryButton extends StatelessWidget {
  final VoidCallback onPressed;
  const RetryButton({super.key, required this.onPressed});

  @override
  Widget build(BuildContext context) => Center(
    child: FilledButton(
      onPressed: onPressed,
      child: const Text('Connexion requise. Réessayer'),
    ),
  );
}
