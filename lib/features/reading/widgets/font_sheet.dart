import 'package:material_ui/material_ui.dart';
import 'package:coran/core/reading_settings.dart';

void showFontSheet(BuildContext context) => showModalBottomSheet(
  context: context,
  builder: (_) => ListenableBuilder(
    listenable: ReadingSettings.instance,
    builder: (_, __) {
      final s = ReadingSettings.instance;
      return Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            for (final e in ReadingSettings.fonts.entries)
              RadioListTile<String>(
                value: e.value,
                groupValue: s.font,
                onChanged: (v) => s.setFont(v!),
                title: Text(e.key),
                secondary: Text(
                  'بِسْمِ ٱللَّهِ',
                  style: TextStyle(fontFamily: e.value, fontSize: 24),
                ),
              ),
            Row(
              children: [
                const Icon(Icons.format_size, size: 18),
                Expanded(
                  child: Slider(
                    min: 22,
                    max: 48,
                    divisions: 13,
                    value: s.size,
                    onChanged: s.setSize,
                  ),
                ),
              ],
            ),
          ],
        ),
      );
    },
  ),
);
