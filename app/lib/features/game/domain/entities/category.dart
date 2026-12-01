/// Question categories. [key] is the value stored in question content.
enum Category {
  general('general'),
  science('science'),
  history('history'),
  geography('geography'),
  sports('sports'),
  technology('technology');

  const Category(this.key);
  final String key;

  static Category? fromKey(String key) {
    for (final c in values) {
      if (c.key == key) return c;
    }
    return null;
  }
}

enum Difficulty {
  easy('easy'),
  medium('medium'),
  hard('hard');

  const Difficulty(this.key);
  final String key;

  static Difficulty? fromKey(String key) {
    for (final d in values) {
      if (d.key == key) return d;
    }
    return null;
  }
}
