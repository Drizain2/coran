import 'package:material_ui/material_ui.dart';
import 'package:coran/core/constants.dart';
import 'lesson_page.dart';
import 'lessons_data.dart';
import 'progress_repository.dart';

class ParcoursPage extends StatefulWidget {
  const ParcoursPage({super.key});
  @override
  State<ParcoursPage> createState() => _ParcoursPageState();
}

class _ParcoursPageState extends State<ParcoursPage> {
  final lessons = buildLessons();
  ProgressRepository? progress;

  @override
  void initState() {
    super.initState();
    ProgressRepository.load().then((v) => setState(() => progress = v));
  }

  Future<void> open(int i) async {
    final score = await Navigator.push<int>(
        context, MaterialPageRoute(builder: (_) => LessonPage(lessons[i])));
    if (score == null) return;
    await progress!.saveResult(i, score, lessons[i].items.length);
    if (mounted) setState(() {});
  }

  @override
  Widget build(BuildContext context) {
    final p = progress;
    return Scaffold(
      appBar: AppBar(title: Text('⭐ ${p?.xp ?? 0} XP   🔥 ${p?.streak ?? 0} j')),
      body: ListView.builder(
        padding: const EdgeInsets.all(16),
        itemCount: lessons.length,
        itemBuilder: (_, i) {
          final free = p != null && p.isUnlocked(i);
          return Card(
            child: ListTile(
              enabled: free,
              leading: Icon(free ? Icons.play_circle : Icons.lock,
                  color: free ? green : Colors.grey, size: 36),
              title: Text(lessons[i].title),
              trailing: Text('⭐' * (p?.stars(i) ?? 0)),
              onTap: () => open(i),
            ),
          );
        },
      ),
    );
  }
}
