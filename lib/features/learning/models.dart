// a = arabe, r = réponse attendue, say = texte lu, wbw = audio d'un mot du Coran
class Item {
  final String a, r;
  final String? say, wbw;
  const Item(this.a, this.r, {this.say, this.wbw});
}

class Lesson {
  final String title;
  final List<Item> items;
  const Lesson(this.title, this.items);
}
