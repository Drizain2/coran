import 'package:material_ui/material_ui.dart';
import 'package:flutter_tts/flutter_tts.dart';
import 'package:coran/core/audio_service.dart';
import 'package:coran/core/constants.dart';
import 'package:coran/shared/widgets/snack.dart';
import 'models.dart';

final _tts = FlutterTts();

// Mot du Coran : audio du récitateur. Lettre ou syllabe : voix du téléphone.
Future<void> playItem(BuildContext context, Item it) async {
  try {
    if (it.wbw != null) {
      await AudioService.instance.play('wbw/${it.wbw}.mp3', wordsBase);
    } else {
      await _tts.setLanguage('ar');
      await _tts.setSpeechRate(0.35);
      await _tts.speak(it.say ?? it.a);
    }
  } catch (_) {
    showSnack(context, 'Son indisponible');
  }
}
