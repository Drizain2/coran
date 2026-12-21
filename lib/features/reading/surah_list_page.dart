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
  late Future<List> data = repo.chapters();

  @override
  Widget build(BuildContext context) => Scaffold(
        appBar: AppBar(title: const Text('Coran')),
        body: FutureBuilder<List>(
          future: data,
          builder: (_, s) {
            if (s.hasError) {
              return RetryButton(
                  onPressed: () => setState(() => data = repo.chapters()));
            }
            if (!s.hasData) {
              return const Center(child: CircularProgressIndicator());
            }
            final list = s.data!;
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
                            SurahPage(list[i]['id'], list[i]['name_simple']))),
              ),
            );
          },
        ),
      );
}
