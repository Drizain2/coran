import 'package:material_ui/material_ui.dart';

class WordText extends StatelessWidget {
  final List<TextSpan> spans;
  final VoidCallback? onTap;
  const WordText(this.spans, {super.key, this.onTap});

  @override
  Widget build(BuildContext context) => InkWell(
        onTap: onTap,
        child: Text.rich(
          TextSpan(children: spans),
          textDirection: TextDirection.rtl,
          style: const TextStyle(fontSize: 30, height: 2),
        ),
      );
}
