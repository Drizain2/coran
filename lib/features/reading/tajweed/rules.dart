import 'package:material_ui/material_ui.dart';

// Règles de tadjwid (lecture Hafs) : classe -> (couleur, nom)
const rules = <String, (Color, String)>{
  'ghunnah': (Color(0xFFD9730D), 'Ghunna (nasalisation)'),
  'qalaqah': (Color(0xFF1E6FD9), 'Qalqala (rebond)'),
  'ikhafa': (Color(0xFF9B2FAE), 'Ikhfa (dissimulation)'),
  'ikhafa_shafawi': (Color(0xFFC2185B), 'Ikhfa shafawi'),
  'iqlab': (Color(0xFF00897B), 'Iqlab (conversion en mim)'),
  'idgham_ghunnah': (Color(0xFF2E7D32), 'Idgham avec ghunna'),
  'idgham_wo_ghunnah': (Color(0xFF689F38), 'Idgham sans ghunna'),
  'idgham_shafawi': (Color(0xFF558B2F), 'Idgham shafawi'),
  'idgham_mutajanisayn': (Color(0xFF827717), 'Idgham mutajanisayn'),
  'idgham_mutaqaribayn': (Color(0xFF9E9D24), 'Idgham mutaqaribayn'),
  'madda_normal': (Color(0xFFC62828), 'Madd naturel'),
  'madda_permissible': (Color(0xFFE53935), 'Madd permis'),
  'madda_obligatory': (Color(0xFFB71C1C), 'Madd obligatoire'),
  'madda_necessary': (Color(0xFF7F0000), 'Madd nécessaire'),
  'ham_wasl': (Colors.grey, 'Hamzat al-wasl'),
  'laam_shamsiyah': (Colors.blueGrey, 'Lam solaire'),
  'slnt': (Colors.grey, 'Lettre muette'),
};
