import 'package:material_ui/material_ui.dart';
import 'package:shared_preferences/shared_preferences.dart';

// Police et taille du texte arabe, mémorisées sur l'appareil
class ReadingSettings extends ChangeNotifier {
  ReadingSettings._();
  static final instance = ReadingSettings._();

  // nom affiché -> nom de la police déclarée dans pubspec.yaml
  static const fonts = {
    'Amiri Coran': 'AmiriQuran',
    'Amiri': 'Amiri',
    'Scheherazade': 'Scheherazade',
  };

  String font = 'AmiriQuran';
  double size = 30;

  Future<void> load() async {
    final p = await SharedPreferences.getInstance();
    font = p.getString('font') ?? font;
    size = p.getDouble('fontSize') ?? size;
    notifyListeners();
  }

  Future<void> setFont(String f) async {
    font = f;
    notifyListeners();
    (await SharedPreferences.getInstance()).setString('font', f);
  }

  Future<void> setSize(double s) async {
    size = s;
    notifyListeners();
    (await SharedPreferences.getInstance()).setDouble('fontSize', s);
  }

  TextStyle get style => TextStyle(fontFamily: font, fontSize: size, height: 2);
}
