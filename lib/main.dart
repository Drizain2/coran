import 'package:material_ui/material_ui.dart';
import 'package:coran/core/constants.dart';
import 'package:coran/core/reading_settings.dart';
import 'package:coran/features/reading/surah_list_page.dart';
import 'package:coran/features/learning/parcours_page.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await ReadingSettings.instance.load();
  runApp(MaterialApp(
    debugShowCheckedModeBanner: false,
    theme: ThemeData(colorSchemeSeed: green),
    home: const AppShell(),
  ));
}

// Seul endroit qui connaît toutes les fonctionnalités
class AppShell extends StatefulWidget {
  const AppShell({super.key});
  @override
  State<AppShell> createState() => _AppShellState();
}

class _AppShellState extends State<AppShell> {
  int tab = 0;

  @override
  Widget build(BuildContext context) => Scaffold(
        body: IndexedStack(index: tab, children: const [
          SurahListPage(),
          ParcoursPage(),
        ]),
        bottomNavigationBar: NavigationBar(
          selectedIndex: tab,
          onDestinationSelected: (i) => setState(() => tab = i),
          destinations: const [
            NavigationDestination(icon: Icon(Icons.menu_book), label: 'Lecture'),
            NavigationDestination(icon: Icon(Icons.school), label: 'Parcours'),
          ],
        ),
      );
}
