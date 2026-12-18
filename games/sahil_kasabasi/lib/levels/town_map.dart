import '../assets.dart';

/// Kasaba haritası veri olarak: karo satırları, süsler ve yapı yerleri.
/// Haritayı değiştirmek = bu dosyayı değiştirmek; motor koduna dokunulmaz.
class TownMapDef {
  const TownMapDef({
    required this.rows,
    required this.legend,
    required this.decorations,
    required this.spots,
  });

  /// Her karakter bir karo; tüm satırlar aynı uzunlukta.
  final List<String> rows;

  /// Karo karakteri → görsel.
  final Map<String, String> legend;

  final List<TownDecor> decorations;

  /// Yapı kimliği → haritadaki yeri.
  final Map<String, TownSpot> spots;

  int get cols => rows.first.length;
  int get rowCount => rows.length;
}

/// Karo koordinatı; kesirli değer karo arasına yerleştirir.
class TownSpot {
  const TownSpot(this.col, this.row);

  final double col;
  final double row;
}

class TownDecor {
  const TownDecor(this.sprite, this.col, this.row);

  final String sprite;
  final double col;
  final double row;
}

// Karo karakterleri
const _grass = 'G';
const _grassAlt = 'g';
const _sand = 'S';
const _sandAlt = 's';
const _water = 'W';
const _forest = 'F';
const _forestAlt = 'f';
const _grove = 'v';

const townMap = TownMapDef(
  rows: [
    'FFfFvGfFF',
    'FfvGGGGfF',
    'fvGGGGGGf',
    'FGGgGGGvF',
    'vGGGGGgGf',
    'fgGGGGGGv',
    'vGGGgGGGG',
    'SSsSSSSsS',
    'SSSSSsSSS',
    'WWWWWWWWW',
    'WWWWWWWWW',
    'WWWWWWWWW',
  ],
  legend: {
    _grass: Assets.townGrass,
    _grassAlt: Assets.townGrassAlt,
    _sand: Assets.townSand,
    _sandAlt: Assets.townSandAlt,
    _water: Assets.townWater,
    _forest: Assets.townForest,
    _forestAlt: Assets.townForestAlt,
    _grove: Assets.townGrove,
  },
  spots: {
    'pier': TownSpot(4, 9),
    'cafe': TownSpot(2, 7.5),
    'harbor': TownSpot(6.5, 6),
    'garden': TownSpot(3, 4),
    'lighthouse': TownSpot(5, 1.3),
  },
  decorations: [
    TownDecor(Assets.townTree2, 3.2, 1.4),
    TownDecor(Assets.townBush, 3.6, 2.6),
    TownDecor(Assets.townTree1, 6.8, 2.6),
    TownDecor(Assets.townPine, 1.4, 3.3),
    TownDecor(Assets.townBush, 5, 3.6),
    TownDecor(Assets.townTree1, 5.2, 5.4),
    TownDecor(Assets.townBush, 4.6, 6.3),
    TownDecor(Assets.townTree2, 1, 6.2),
    TownDecor(Assets.townBush, 8.4, 7.4),
  ],
);
