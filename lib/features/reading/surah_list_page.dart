import 'package:material_ui/material_ui.dart';
import 'package:coran/shared/widgets/retry_button.dart';
import 'data/quran_repository.dart';
import 'surah_page.dart';

class SurahListPage extends StatefulWidget {
  const SurahListPage({super.key});
  @override
  State<SurahListPage> createState() => _SurahListPageState();
}

class _SurahListPageState extends State<SurahListPage> {
  final repo = QuranRepository();
  late Future<List<List>> data = load();
  Future<List<List>> load() => Future.wait([repo.chapters(), repo.juzs()]);

  @override
  Widget build(BuildContext context) => Scaffold(
        appBar: AppBar(title: const Text('Coran')),
        body: FutureBuilder<List<List>>(
          future: data,
          builder: (_, s) {
            if (s.hasError) {
              return RetryButton(onPressed: () => setState(() => data = load()));
            }
            if (!s.hasData) {
              return const Center(child: CircularProgressIndicator());
            }
            final byId = {for (final c in s.data![0]) '${c['id']}': c};
            final juzs = s.data![1];
            return ListView.builder(
              itemCount: juzs.length,
              itemBuilder: (_, i) {
                final mapping = Map<String, dynamic>.from(juzs[i]['verse_mapping']);
                final ids = mapping.keys.toList()
                  ..sort((a, b) => int.parse(a).compareTo(int.parse(b)));
                return ExpansionTile(
                  title: Text('Juz ${juzs[i]['juz_number']}'),
                  children: [
                    for (final id in ids) _tile(context, byId[id]!, mapping[id]),
                  ],
                );
              },
            );
          },
        ),
      );

  Widget _tile(BuildContext context, Map c, String range) {
    final r = range.split('-').map(int.parse).toList();
    return ListTile(
      leading: CircleAvatar(child: Text('${c['id']}')),
      title: Text(c['name_simple']),
      subtitle: Text('versets ${r.first}–${r.last}'),
      trailing: Text(c['name_arabic'], style: const TextStyle(fontSize: 22)),
      onTap: () => Navigator.push(
          context,
          MaterialPageRoute(
              builder: (_) =>
                  SurahPage(c['id'], c['name_simple'], from: r.first, to: r.last))),
    );
  }
}
