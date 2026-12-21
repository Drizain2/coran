import 'package:material_ui/material_ui.dart';
import 'rules.dart';

void showTajweedLegend(BuildContext context) => showModalBottomSheet(
    context: context,
    builder: (_) => ListView(children: [
          for (final r in rules.values)
            ListTile(
                dense: true,
                leading: CircleAvatar(backgroundColor: r.$1, radius: 8),
                title: Text(r.$2))
        ]));
