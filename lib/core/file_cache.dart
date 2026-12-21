import 'dart:convert';
import 'dart:io';
import 'package:http/http.dart' as http;
import 'package:path_provider/path_provider.dart';

Future<File> localFile(String name) async {
  final dir = await getApplicationDocumentsDirectory();
  return File('${dir.path}/${name.replaceAll('/', '_')}');
}

// Télécharge une seule fois, puis réutilise le fichier local (hors ligne)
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
