import 'models.dart';

const letters = 'ا:alif,ب:bā,ت:tā,ث:thā,ج:jīm,ح:ḥā,خ:khā,د:dāl,ذ:dhāl,ر:rā,'
    'ز:zāy,س:sīn,ش:shīn,ص:ṣād,ض:ḍād,ط:ṭā,ظ:ẓā,ع:ʿayn,غ:ghayn,ف:fā,'
    'ق:qāf,ك:kāf,ل:lām,م:mīm,ن:nūn,ه:hā,و:wāw,ي:yā';

List<Lesson> buildLessons() {
  final abc = letters.split(',').map((e) {
    final p = e.split(':');
    return Item(p[0], p[1]);
  }).toList();
  Item syl(String c, String mark, String r) => Item('$c$mark', r, say: '$c$mark');
  return [
    for (var i = 0; i < 4; i++)
      Lesson('Alphabet ${i + 1}', abc.sublist(i * 7, i * 7 + 7)),
    for (final v in [('Fatha', '\u064E', 'a'), ('Kasra', '\u0650', 'i'), ('Damma', '\u064F', 'u')])
      Lesson(v.$1, [
        for (final c in [('ب', 'b'), ('ت', 't'), ('س', 's'), ('م', 'm'), ('ن', 'n'), ('ل', 'l')])
          syl(c.$1, v.$2, '${c.$2}${v.$3}')
      ]),
    Lesson('Tanwin', [
      syl('ب', '\u064B', 'ban'), syl('ب', '\u064D', 'bin'), syl('ب', '\u064C', 'bun'),
      syl('م', '\u064B', 'man'), syl('م', '\u064D', 'min'), syl('م', '\u064C', 'mun'),
    ]),
    const Lesson('Sukun et shadda', [
      Item('مِنْ', 'min', say: 'مِنْ'), Item('قُلْ', 'qul', say: 'قُلْ'),
      Item('رَبِّ', 'rabbi', say: 'رَبِّ'), Item('إِنَّ', 'inna', say: 'إِنَّ'),
    ]),
    const Lesson('Former des mots', [
      Item('بِسْمِ', 'bismi', wbw: '001_001_001'),
      Item('ٱلْحَمْدُ', 'al-ḥamdu', wbw: '001_002_001'),
      Item('يَوْمِ', 'yawmi', wbw: '001_004_002'),
      Item('هُوَ', 'huwa', wbw: '112_001_002'),
    ]),
    const Lesson('Mots fréquents 1', [
      Item('ٱللَّهِ', 'Allah', wbw: '001_001_002'),
      Item('مِن', 'de', wbw: '114_004_001'),
      Item('رَبِّ', 'Seigneur', wbw: '001_002_003'),
      Item('قُلْ', 'dis', wbw: '112_001_001'),
    ]),
    const Lesson('Mots fréquents 2', [
      Item('إِنَّ', 'certes', wbw: '103_002_001'),
      Item('لَا', 'ne… pas', wbw: '002_002_003'),
      Item('فِيهِ', 'en lui', wbw: '002_002_005'),
      Item('عَلَيْهِمْ', 'sur eux', wbw: '001_007_004'),
    ]),
  ];
}
