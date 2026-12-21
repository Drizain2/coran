import 'package:material_ui/material_ui.dart';
import 'rules.dart';

// Découpe le texte balisé en mots, chaque mot en segments colorés
List<List<TextSpan>> parseTajweed(String html) {
  final words = <List<TextSpan>>[[]];
  final clean = html.replaceAll(RegExp(r'<span class=.?end.*?</span>'), '');
  final tag = RegExp(r'<(\w+) class="?(\w+)"?>(.*?)</\1>|([^<]+)');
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
