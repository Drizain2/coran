import 'package:material_ui/material_ui.dart';
import 'lesson_audio.dart';
import 'models.dart';
import 'widgets/arabic_card.dart';
import 'widgets/quiz_option.dart';

class LessonPage extends StatefulWidget {
  final Lesson lesson;
  const LessonPage(this.lesson, {super.key});
  @override
  State<LessonPage> createState() => _LessonPageState();
}

class _LessonPageState extends State<LessonPage> {
  int i = 0, score = 0;
  bool quiz = false;
  String? picked;
  List<String> options = [];
  late final order = [...widget.lesson.items];

  void prepare() {
    final others = order.map((e) => e.r).where((r) => r != order[i].r).toList()
      ..shuffle();
    options = [order[i].r, ...others.take(3)]..shuffle();
    picked = null;
  }

  void next() {
    if (i + 1 < order.length) {
      setState(() {
        i++;
        if (quiz) prepare();
      });
    } else if (!quiz) {
      setState(() {
        quiz = true;
        i = 0;
        order.shuffle();
        prepare();
      });
    } else {
      Navigator.pop(context, score);
    }
  }

  void answer(String o) {
    if (picked != null) return;
    setState(() {
      picked = o;
      if (o == order[i].r) score++;
    });
  }

  @override
  Widget build(BuildContext context) {
    final it = order[i];
    return Scaffold(
      appBar: AppBar(title: Text(widget.lesson.title)),
      body: Padding(
        padding: const EdgeInsets.all(24),
        child: Column(children: [
          LinearProgressIndicator(value: (i + 1) / order.length),
          const Spacer(),
          ArabicCard(
              arabic: it.a,
              answer: quiz ? null : it.r,
              onListen: () => playItem(context, it)),
          const Spacer(),
          if (quiz)
            for (final o in options)
              QuizOption(
                  text: o,
                  correct: picked == null ? null : o == it.r,
                  picked: o == picked,
                  onTap: () => answer(o)),
          const SizedBox(height: 12),
          FilledButton(
              onPressed: quiz && picked == null ? null : next,
              child: const Text('Continuer')),
        ]),
      ),
    );
  }
}
