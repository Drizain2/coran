import 'package:material_ui/material_ui.dart';
import 'package:coran/core/reading_settings.dart';
import 'package:coran/shared/widgets/retry_button.dart';
import 'package:coran/shared/widgets/snack.dart';
import 'data/quran_repository.dart';
import 'tajweed/legend_sheet.dart';
import 'widgets/font_sheet.dart';
import 'widgets/verse_tile.dart';

class SurahPage extends StatefulWidget {
  final int id;
  final String name;
  final int from,
      to; // versets à afficher (une sourate peut chevaucher deux juz)
  const SurahPage(
    this.id,
    this.name, {
    super.key,
    this.from = 1,
    this.to = 999,
  });
  @override
  State<SurahPage> createState() => _SurahPageState();
}

class _SurahPageState extends State<SurahPage> {
  final repo = QuranRepository();
  late Future<List> verses = load();
  bool busy = false;
  int done = 0, total = 0;

  Future<List> load() async => (await repo.verses(widget.id))
      .where(
        (v) =>
            v['verse_number'] >= widget.from && v['verse_number'] <= widget.to,
      )
      .toList();

  Future<void> downloadAll() async {
    if (busy) return;
    setState(() {
      busy = true;
      done = 0;
    });
    try {
      await repo.downloadSurah(await verses, (d, t) {
        if (!mounted) return false;
        setState(() {
          done = d;
          total = t;
        });
        return true;
      });
      if (mounted) showSnack(context, 'Disponible hors ligne ✓');
    } catch (error) {
      print("error ${error}");
      if (mounted) showSnack(context, 'Échec du téléchargement, réessayer');
    }
    if (mounted) setState(() => busy = false);
  }

  @override
  Widget build(BuildContext context) => Scaffold(
    appBar: AppBar(
      title: Text(busy ? '${widget.name}  $done/$total' : widget.name),
      actions: [
        IconButton(
          onPressed: () => showFontSheet(context),
          icon: const Icon(Icons.text_fields),
        ),
        IconButton(
          onPressed: () => showTajweedLegend(context),
          icon: const Icon(Icons.palette),
        ),
        IconButton(onPressed: downloadAll, icon: const Icon(Icons.download)),
      ],
      bottom: busy
          ? PreferredSize(
              preferredSize: const Size.fromHeight(4),
              child: LinearProgressIndicator(
                value: total == 0 ? null : done / total,
              ),
            )
          : null,
    ),
    body: FutureBuilder<List>(
      future: verses,
      builder: (_, s) {
        if (s.hasError) {
          return RetryButton(onPressed: () => setState(() => verses = load()));
        }
        if (!s.hasData) {
          return const Center(child: CircularProgressIndicator());
        }
        return ListenableBuilder(
          listenable: ReadingSettings.instance,
          builder: (_, __) => ListView.separated(
            padding: const EdgeInsets.all(16),
            itemCount: s.data!.length,
            separatorBuilder: (_, __) => const Divider(),
            itemBuilder: (_, i) =>
                VerseTile(s.data![i], style: ReadingSettings.instance.style),
          ),
        );
      },
    ),
  );
}
