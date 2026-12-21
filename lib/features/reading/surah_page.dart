import 'package:material_ui/material_ui.dart';
import 'package:coran/shared/widgets/retry_button.dart';
import 'data/quran_repository.dart';
import 'tajweed/legend_sheet.dart';
import 'widgets/verse_tile.dart';

class SurahPage extends StatefulWidget {
  final int id;
  final String name;
  const SurahPage(this.id, this.name, {super.key});
  @override
  State<SurahPage> createState() => _SurahPageState();
}

class _SurahPageState extends State<SurahPage> {
  final repo = QuranRepository();
  late Future<List> verses = repo.verses(widget.id);
  String? progress;

  Future<void> downloadAll() async {
    try {
      await repo.downloadSurah((await verses), (done, total) {
        if (!mounted) return false;
        setState(() => progress = '$done/$total');
        return true;
      });
      if (mounted) setState(() => progress = 'Hors ligne ✓');
    } catch (_) {
      if (mounted) setState(() => progress = 'Échec, réessayer');
    }
  }

  @override
  Widget build(BuildContext context) => Scaffold(
        appBar: AppBar(title: Text(progress ?? widget.name), actions: [
          IconButton(
              onPressed: () => showTajweedLegend(context),
              icon: const Icon(Icons.palette)),
          IconButton(onPressed: downloadAll, icon: const Icon(Icons.download)),
        ]),
        body: FutureBuilder<List>(
          future: verses,
          builder: (_, s) {
            if (s.hasError) {
              return RetryButton(
                  onPressed: () =>
                      setState(() => verses = repo.verses(widget.id)));
            }
            if (!s.hasData) {
              return const Center(child: CircularProgressIndicator());
            }
            return ListView.separated(
              padding: const EdgeInsets.all(16),
              itemCount: s.data!.length,
              separatorBuilder: (_, _) => const Divider(),
              itemBuilder: (_, i) => VerseTile(s.data![i]),
            );
          },
        ),
      );
}
