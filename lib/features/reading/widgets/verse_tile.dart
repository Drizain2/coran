import 'package:material_ui/material_ui.dart';
import 'package:coran/core/audio_service.dart';
import 'package:coran/core/constants.dart';
import 'package:coran/shared/widgets/snack.dart';
import '../tajweed/tajweed_parser.dart';
import 'word_text.dart';

class VerseTile extends StatelessWidget {
  final Map verse;
  const VerseTile(this.verse, {super.key});

  Future<void> _play(BuildContext context, String path, String base) async {
    try {
      await AudioService.instance.play(path, base);
    } catch (_) {
      showSnack(context, 'Audio non téléchargé : connexion requise');
    }
  }

  @override
  Widget build(BuildContext context) {
    final audio = (verse['words'] as List)
        .where((w) => w['char_type_name'] == 'word')
        .toList();
    final words = parseTajweed(verse['text_uthmani_tajweed']);
    return Column(
      children: [
        Row(
          children: [
            Text(verse['verse_key']),
            IconButton(
              icon: const Icon(Icons.play_circle, color: green),
              onPressed: () =>
                  _play(context, verse['audio']['url'], versesBase),
            ),
          ],
        ),
        SizedBox(
          width: double.infinity,
          child: Wrap(
            textDirection: TextDirection.rtl,
            spacing: 10,
            children: [
              for (var k = 0; k < words.length; k++)
                WordText(
                  words[k],
                  onTap: k < audio.length && audio[k]['audio_url'] != null
                      ? () => _play(context, audio[k]['audio_url'], wordsBase)
                      : null,
                ),
            ],
          ),
        ),
      ],
    );
  }
}
