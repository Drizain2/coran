import 'package:audioplayers/audioplayers.dart';
import 'file_cache.dart';

// Un seul lecteur partagé par toute l'application
class AudioService {
  AudioService._();
  static final instance = AudioService._();
  final _player = AudioPlayer();

  String full(String path, String base) => path.startsWith('http')
      ? path
      : path.startsWith('//')
          ? 'https:$path'
          : '$base$path';

  Future<void> cache(String path, String base) =>
      download(full(path, base), path);

  Future<void> play(String path, String base) async {
    final f = await download(full(path, base), path);
    await _player.stop();
    await _player.play(DeviceFileSource(f.path));
  }
}
