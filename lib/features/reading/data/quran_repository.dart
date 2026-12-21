import 'package:coran/core/audio_service.dart';
import 'package:coran/core/constants.dart';
import 'package:coran/core/file_cache.dart';

class QuranRepository {
  Future<List> chapters() async =>
      (await getJson('$api/chapters?language=fr', 'chapters.json'))['chapters'];

  // Les 30 juz, avec pour chacun les sourates et versets concernés
  Future<List> juzs() async =>
      (await getJson('$api/juzs', 'juzs.json'))['juzs'];

  Future<List> verses(int chapterId) async {
    final all = [];
    int? page = 1;
    while (page != null) {
      final j = await getJson(
        '$api/verses/by_chapter/$chapterId?words=true&audio=7'
            '&fields=text_uthmani_tajweed&per_page=50&page=$page',
        's${chapterId}_$page.json',
      );
      all.addAll(j['verses']);
      page = j['pagination']['next_page'];
    }
    return all;
  }

  // onProgress renvoie false pour arrêter (ex. écran quitté)
  Future<void> downloadSurah(
    List verses,
    bool Function(int done, int total) onProgress,
  ) async {
    final audio = AudioService.instance;
    for (var i = 0; i < verses.length; i++) {
      if (!onProgress(i + 1, verses.length)) return;
      await audio.cache(verses[i]['audio']['url'], versesBase);
      for (final w in verses[i]['words']) {
        final u = w['audio_url'] as String?;
        if (u != null) await audio.cache(u, wordsBase);
      }
    }
  }
}
