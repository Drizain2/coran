import 'package:material_ui/material_ui.dart';
import 'package:coran/core/constants.dart';

class ArabicCard extends StatelessWidget {
  final String arabic;
  final String? answer; // affiché seulement pendant l'apprentissage
  final VoidCallback onListen;
  const ArabicCard(
      {super.key, required this.arabic, this.answer, required this.onListen});

  @override
  Widget build(BuildContext context) => Column(children: [
        Text(arabic,
            textDirection: TextDirection.rtl,
            style: const TextStyle(fontSize: 90)),
        IconButton(
            iconSize: 48,
            icon: const Icon(Icons.volume_up, color: green),
            onPressed: onListen),
        if (answer != null) Text(answer!, style: const TextStyle(fontSize: 28)),
      ]);
}
