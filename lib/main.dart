import 'dart:convert';
import 'dart:io';
import 'package:material_ui/material_ui.dart';
import 'package:http/http.dart' as http;
import 'package:path_provider/path_provider.dart';
import 'package:audioplayers/audioplayers.dart';
import 'parcours.dart';

const api = 'https://api.quran.com/api/v4';
const green = Color(0xFF0E5A4A);

// Règles de tadjwid (lecture Hafs) : classe -> (couleur, nom)
const rules = <String, (Color, String)>{
  'ghunnah': (Color(0xFFD9730D), 'Ghunna (nasalisation)'),
  'qalaqah': (Color(0xFF1E6FD9), 'Qalqala (rebond)'),
  'ikhafa': (Color(0xFF9B2FAE), 'Ikhfa (dissimulation)'),
  'ikhafa_shafawi': (Color(0xFFC2185B), 'Ikhfa shafawi'),
  'iqlab': (Color(0xFF00897B), 'Iqlab (conversion en mim)'),
  'idgham_ghunnah': (Color(0xFF2E7D32), 'Idgham avec ghunna'),
  'idgham_wo_ghunnah': (Color(0xFF689F38), 'Idgham sans ghunna'),
  'idgham_shafawi': (Color(0xFF558B2F), 'Idgham shafawi'),
  'idgham_mutajanisayn': (Color(0xFF827717), 'Idgham mutajanisayn'),
  'idgham_mutaqaribayn': (Color(0xFF9E9D24), 'Idgham mutaqaribayn'),
  'madda_normal': (Color(0xFFC62828), 'Madd naturel'),
  'madda_permissible': (Color(0xFFE53935), 'Madd permis'),
  'madda_obligatory': (Color(0xFFB71C1C), 'Madd obligatoire'),
  'madda_necessary': (Color(0xFF7F0000), 'Madd nécessaire'),
  'ham_wasl': (Colors.grey, 'Hamzat al-wasl'),
  'laam_shamsiyah': (Colors.blueGrey, 'Lam solaire'),
  'slnt': (Colors.grey, 'Lettre muette'),
};

void main() => runApp(MaterialApp(
      debugShowCheckedModeBanner: false,
      theme: ThemeData(colorSchemeSeed: green),
      home: const Home(),
    ));

Future<File> localFile(String name) async {
  final dir = await getApplicationDocumentsDirectory();
  return File('${dir.path}/${name.replaceAll('/', '_')}');
}

Future<File> download(String url, String name) async {
  final f = await localFile(name);
  if (await f.exists()) return f;
  final r = await http.get(Uri.parse(url));
  if (r.statusCode != 200) throw Exception('Erreur ${r.statusCode}');
  final tmp = File('${f.path}.tmp');
  await tmp.writeAsBytes(r.bodyBytes);
  return tmp.rename(f.path);
}

Future<Map> getJson(String url, String name) async =>
    jsonDecode(await (await download(url, name)).readAsString());

class Home extends StatefulWidget {
  const Home({super.key});
  @override
  State<Home> createState() => _HomeState();
}

class _HomeState extends State<Home> {
  late Future<Map> data = load();
  Future<Map> load() => getJson('$api/chapters?language=fr', 'chapters.json');

  @override
  Widget build(BuildContext context) => Scaffold(
        appBar: AppBar(title: const Text('Coran'), actions: [
          IconButton(
              icon: const Icon(Icons.school),
              onPressed: () => Navigator.push(context,
                  MaterialPageRoute(builder: (_) => const Parcours()))),
        ]),
        body: FutureBuilder<Map>(
          future: data,
          builder: (_, s) {
            if (s.hasError) {
              return Center(
                  child: FilledButton(
                      onPressed: () => setState(() => data = load()),
                      child: const Text('Connexion requise. Réessayer')));
            }
            if (!s.hasData) {
              return const Center(child: CircularProgressIndicator());
            }
            final List list = s.data!['chapters'];
            return ListView.builder(
              itemCount: list.length,
              itemBuilder: (c, i) => ListTile(
                leading: CircleAvatar(child: Text('${list[i]['id']}')),
                title: Text(list[i]['name_simple']),
                trailing: Text(list[i]['name_arabic'],
                    style: const TextStyle(fontSize: 22)),
                onTap: () => Navigator.push(
                    c,
                    MaterialPageRoute(
                        builder: (_) =>
                            Surah(list[i]['id'], list[i]['name_simple']))),
              ),
            );
          },
        ),
      );
}

// Découpe le texte balisé en mots, chaque mot en segments colorés
List<List<TextSpan>> parse(String html) {
  final words = <List<TextSpan>>[[]];
  final clean = html.replaceAll(RegExp(r'<span class=.?end.*?</span>'), '');
  final tag = RegExp(r'<(\w+) class=.?(\w+).?>(.*?)</\1>|([^<]+)');
  for (final m in tag.allMatches(clean)) {
    final color = rules[m[2]]?.$1;
    final parts = (m[3] ?? m[4]!).split(' ');
    for (var i = 0; i < parts.length; i++) {
      if (i > 0) words.add([]);
      if (parts[i].isNotEmpty) {
        words.last.add(TextSpan(text: parts[i], style: TextStyle(color: color)));
      }
    }
  }
  // Les signes d'arrêt seuls restent collés au mot précédent
  final out = <List<TextSpan>>[];
  final letter = RegExp('[\u0621-\u064A\u0671]');
  for (final w in words.where((w) => w.isNotEmpty)) {
    if (out.isNotEmpty && !letter.hasMatch(w.map((s) => s.text).join())) {
      out.last.addAll(w);
    } else {
      out.add(w);
    }
  }
  return out;
}

class Surah extends StatefulWidget {
  final int id;
  final String name;
  const Surah(this.id, this.name, {super.key});
  @override
  State<Surah> createState() => _SurahState();
}

class _SurahState extends State<Surah> {
  final player = AudioPlayer();
  late Future<List> verses = load();
  String? progress;

  Future<List> load() async {
    final all = [];
    int? page = 1;
    while (page != null) {
      final j = await getJson(
          '$api/verses/by_chapter/${widget.id}?words=true&audio=7'
              '&fields=text_uthmani_tajweed&per_page=50&page=$page',
          's${widget.id}_$page.json');
      all.addAll(j['verses']);
      page = j['pagination']['next_page'];
    }
    return all;
  }

  String full(String path, String base) => path.startsWith('http')
      ? path
      : path.startsWith('//')
          ? 'https:$path'
          : '$base$path';

  Future<void> play(String path, String base) async {
    try {
      final f = await download(full(path, base), path);
      await player.stop();
      await player.play(DeviceFileSource(f.path));
    } catch (_) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(const SnackBar(
            content: Text('Audio non téléchargé : connexion requise')));
      }
    }
  }

  Future<void> downloadAll() async {
    try {
      final list = await verses;
      for (var i = 0; i < list.length; i++) {
        if (!mounted) return;
        setState(() => progress = '${i + 1}/${list.length}');
        final a = list[i]['audio']['url'] as String;
        await download(full(a, 'https://verses.quran.com/'), a);
        for (final w in list[i]['words']) {
          final u = w['audio_url'] as String?;
          if (u != null) {
            await download(full(u, 'https://audio.qurancdn.com/'), u);
          }
        }
      }
      if (mounted) setState(() => progress = 'Hors ligne ✓');
    } catch (_) {
      if (mounted) setState(() => progress = 'Échec, réessayer');
    }
  }

  void legend() => showModalBottomSheet(
      context: context,
      builder: (_) => ListView(children: [
            for (final r in rules.values)
              ListTile(
                  dense: true,
                  leading: CircleAvatar(backgroundColor: r.$1, radius: 8),
                  title: Text(r.$2))
          ]));

  @override
  void dispose() {
    player.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => Scaffold(
        appBar: AppBar(title: Text(progress ?? widget.name), actions: [
          IconButton(onPressed: legend, icon: const Icon(Icons.palette)),
          IconButton(onPressed: downloadAll, icon: const Icon(Icons.download)),
        ]),
        body: FutureBuilder<List>(
          future: verses,
          builder: (_, s) {
            if (s.hasError) {
              return Center(
                  child: FilledButton(
                      onPressed: () => setState(() => verses = load()),
                      child: const Text('Connexion requise. Réessayer')));
            }
            if (!s.hasData) {
              return const Center(child: CircularProgressIndicator());
            }
            return ListView.separated(
              padding: const EdgeInsets.all(16),
              itemCount: s.data!.length,
              separatorBuilder: (_, _) => const Divider(),
              itemBuilder: (_, i) {
                final v = s.data![i];
                final audio = (v['words'] as List)
                    .where((w) => w['char_type_name'] == 'word')
                    .toList();
                final words = parse(v['text_uthmani_tajweed']);
                return Column(children: [
                  Row(children: [
                    Text(v['verse_key']),
                    IconButton(
                        icon: const Icon(Icons.play_circle, color: green),
                        onPressed: () => play(
                            v['audio']['url'], 'https://verses.quran.com/')),
                  ]),
                  SizedBox(
                    width: double.infinity,
                    child: Wrap(
                      textDirection: TextDirection.rtl,
                      spacing: 10,
                      children: [
                        for (var k = 0; k < words.length; k++)
                          InkWell(
                            onTap: k < audio.length &&
                                    audio[k]['audio_url'] != null
                                ? () => play(audio[k]['audio_url'],
                                    'https://audio.qurancdn.com/')
                                : null,
                            child: Text.rich(
                              TextSpan(children: words[k]),
                              textDirection: TextDirection.rtl,
                              style: const TextStyle(fontSize: 30, height: 2),
                            ),
                          ),
                      ],
                    ),
                  ),
                ]);
              },
            );
          },
        ),
      );
}
