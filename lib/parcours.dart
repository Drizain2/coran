import 'package:material_ui/material_ui.dart';
import 'package:flutter_tts/flutter_tts.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:audioplayers/audioplayers.dart';
import 'main.dart' show download, green;

// a = arabe, r = réponse attendue, say = texte lu, wbw = audio d'un mot du Coran
class Item {
  final String a, r;
  final String? say, wbw;
  const Item(this.a, this.r, {this.say, this.wbw});
}

class Lesson {
  final String title;
  final List<Item> items;
  const Lesson(this.title, this.items);
}

const letters = 'ا:alif,ب:bā,ت:tā,ث:thā,ج:jīm,ح:ḥā,خ:khā,د:dāl,ذ:dhāl,ر:rā,'
    'ز:zāy,س:sīn,ش:shīn,ص:ṣād,ض:ḍād,ط:ṭā,ظ:ẓā,ع:ʿayn,غ:ghayn,ف:fā,'
    'ق:qāf,ك:kāf,ل:lām,م:mīm,ن:nūn,ه:hā,و:wāw,ي:yā';

List<Lesson> buildLessons() {
  final abc = letters.split(',').map((e) {
    final p = e.split(':');
    return Item(p[0], p[1]);
  }).toList();
  Item syl(String c, String mark, String r) => Item('$c$mark', r, say: '$c$mark');
  return [
    for (var i = 0; i < 4; i++)
      Lesson('Alphabet ${i + 1}', abc.sublist(i * 7, i * 7 + 7)),
    for (final v in [('Fatha', '\u064E', 'a'), ('Kasra', '\u0650', 'i'), ('Damma', '\u064F', 'u')])
      Lesson(v.$1, [
        for (final c in [('ب', 'b'), ('ت', 't'), ('س', 's'), ('م', 'm'), ('ن', 'n'), ('ل', 'l')])
          syl(c.$1, v.$2, '${c.$2}${v.$3}')
      ]),
    Lesson('Tanwin', [
      syl('ب', '\u064B', 'ban'), syl('ب', '\u064D', 'bin'), syl('ب', '\u064C', 'bun'),
      syl('م', '\u064B', 'man'), syl('م', '\u064D', 'min'), syl('م', '\u064C', 'mun'),
    ]),
    const Lesson('Sukun et shadda', [
      Item('مِنْ', 'min', say: 'مِنْ'), Item('قُلْ', 'qul', say: 'قُلْ'),
      Item('رَبِّ', 'rabbi', say: 'رَبِّ'), Item('إِنَّ', 'inna', say: 'إِنَّ'),
    ]),
    const Lesson('Former des mots', [
      Item('بِسْمِ', 'bismi', wbw: '001_001_001'),
      Item('ٱلْحَمْدُ', 'al-ḥamdu', wbw: '001_002_001'),
      Item('يَوْمِ', 'yawmi', wbw: '001_004_002'),
      Item('هُوَ', 'huwa', wbw: '112_001_002'),
    ]),
    const Lesson('Mots fréquents 1', [
      Item('ٱللَّهِ', 'Allah', wbw: '001_001_002'),
      Item('مِن', 'de', wbw: '114_004_001'),
      Item('رَبِّ', 'Seigneur', wbw: '001_002_003'),
      Item('قُلْ', 'dis', wbw: '112_001_001'),
    ]),
    const Lesson('Mots fréquents 2', [
      Item('إِنَّ', 'certes', wbw: '103_002_001'),
      Item('لَا', 'ne… pas', wbw: '002_002_003'),
      Item('فِيهِ', 'en lui', wbw: '002_002_005'),
      Item('عَلَيْهِمْ', 'sur eux', wbw: '001_007_004'),
    ]),
  ];
}

final player = AudioPlayer();
final tts = FlutterTts();

Future<void> hear(BuildContext context, Item it) async {
  try {
    if (it.wbw != null) {
      final path = 'wbw/${it.wbw}.mp3';
      final f = await download('https://audio.qurancdn.com/$path', path);
      await player.play(DeviceFileSource(f.path));
    } else {
      await tts.setLanguage('ar');
      await tts.setSpeechRate(0.35);
      // Pour une lettre seule, on lit son nom complet
      await tts.speak(it.say ?? it.a);
    }
  } catch (_) {
    if (context.mounted) {
      ScaffoldMessenger.of(context)
          .showSnackBar(const SnackBar(content: Text('Son indisponible')));
    }
  }
}

class Parcours extends StatefulWidget {
  const Parcours({super.key});
  @override
  State<Parcours> createState() => _ParcoursState();
}

class _ParcoursState extends State<Parcours> {
  final lessons = buildLessons();
  SharedPreferences? p;

  @override
  void initState() {
    super.initState();
    SharedPreferences.getInstance().then((v) => setState(() => p = v));
  }

  int stars(int i) => p?.getInt('stars$i') ?? 0;

  Future<void> open(int i) async {
    final score = await Navigator.push<int>(
        context, MaterialPageRoute(builder: (_) => LessonPage(lessons[i])));
    if (score == null) return;
    final total = lessons[i].items.length;
    final n = score == total ? 3 : score / total >= .8 ? 2 : score / total >= .6 ? 1 : 0;
    if (n > stars(i)) await p!.setInt('stars$i', n);
    await p!.setInt('xp', (p!.getInt('xp') ?? 0) + score * 10);
    // Série de jours consécutifs
    final now = DateTime.now();
    final day = DateTime.utc(now.year, now.month, now.day).millisecondsSinceEpoch ~/ 86400000;
    final last = p!.getInt('day') ?? 0;
    if (day != last) {
      await p!.setInt('streak', day == last + 1 ? (p!.getInt('streak') ?? 0) + 1 : 1);
      await p!.setInt('day', day);
    }
    if (mounted) setState(() {});
  }

  @override
  Widget build(BuildContext context) => Scaffold(
        appBar: AppBar(title: Text(
            '⭐ ${p?.getInt('xp') ?? 0} XP   🔥 ${p?.getInt('streak') ?? 0} j')),
        body: ListView.builder(
          padding: const EdgeInsets.all(16),
          itemCount: lessons.length,
          itemBuilder: (_, i) {
            final free = p != null && (i == 0 || stars(i - 1) > 0);
            return Card(
              child: ListTile(
                enabled: free,
                leading: Icon(free ? Icons.play_circle : Icons.lock,
                    color: free ? green : Colors.grey, size: 36),
                title: Text(lessons[i].title),
                trailing: Text('⭐' * stars(i)),
                onTap: () => open(i),
              ),
            );
          },
        ),
      );
}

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
    final others = order.map((e) => e.r).where((r) => r != order[i].r).toList()..shuffle();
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
          Text(it.a, textDirection: TextDirection.rtl, style: const TextStyle(fontSize: 90)),
          IconButton(
              iconSize: 48,
              icon: const Icon(Icons.volume_up, color: green),
              onPressed: () => hear(context, it)),
          if (!quiz) Text(it.r, style: const TextStyle(fontSize: 28)),
          const Spacer(),
          if (quiz)
            for (final o in options)
              SizedBox(
                width: double.infinity,
                child: OutlinedButton(
                  style: OutlinedButton.styleFrom(
                      backgroundColor: picked == null
                          ? null
                          : o == it.r
                              ? Colors.green.withValues(alpha: .3)
                              : o == picked
                                  ? Colors.red.withValues(alpha: .3)
                                  : null),
                  onPressed: () {
                    if (picked != null) return;
                    setState(() {
                      picked = o;
                      if (o == it.r) score++;
                    });
                  },
                  child: Text(o),
                ),
              ),
          const SizedBox(height: 12),
          FilledButton(
              onPressed: quiz && picked == null ? null : next,
              child: const Text('Continuer')),
        ]),
      ),
    );
  }
}
