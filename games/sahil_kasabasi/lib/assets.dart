import 'levels/items.dart';
import 'levels/town.dart';
import 'state/cell_value.dart';

/// Asset yollarının tek kaynağı. Flame 'assets/images/' ve 'assets/audio/'
/// altından okur.
class Assets {
  Assets._();

  static const imagesRoot = 'assets/images/';
  static const audioRoot = 'assets/audio/';

  static String item(String value) => 'items/$value.png';
  static String generator(String id) => 'generators/$id.png';

  /// Hücre değerinin görseli (eşya ya da üretici).
  static String ofValue(String value) {
    final gen = generatorOf(value);
    return gen != null ? generator(gen.id) : item(value);
  }

  static const coin = 'ui/coin.png';
  static const star = 'ui/star.png';
  static const starOutline = 'ui/star_outline.png';
  static const check = 'ui/icon_checkmark.png';

  // Kasaba haritası
  static const townGrass = 'town/grass.png';
  static const townGrassAlt = 'town/grass_alt.png';
  static const townSand = 'town/sand.png';
  static const townSandAlt = 'town/sand_alt.png';
  static const townWater = 'town/water.png';
  static const townForest = 'town/forest.png';
  static const townForestAlt = 'town/forest_alt.png';
  static const townGrove = 'town/grove.png';
  static const townRuin = 'town/ruin.png';
  static const townTree1 = 'town/tree_1.png';
  static const townTree2 = 'town/tree_2.png';
  static const townPine = 'town/pine.png';
  static const townBush = 'town/bush.png';

  /// Flutter Image.asset için tam yol.
  static String flutter(String path) => '$imagesRoot$path';

  // Sesler
  static const sfxTap = 'tap.ogg';
  static const sfxDrop = 'drop.ogg';
  static const sfxMerge = 'merge.ogg';
  static const sfxError = 'error.ogg';
  static const sfxOrder = 'order.ogg';
  static const sfxBuild = 'build.ogg';
  static const sfxLevelUp = 'levelup.ogg';

  static const allSounds = [
    sfxLevelUp,
    sfxTap,
    sfxDrop,
    sfxMerge,
    sfxError,
    sfxOrder,
    sfxBuild,
  ];

  /// Flame'in önceden yükleyeceği görseller.
  static List<String> get gameImages => [
    for (final c in itemChains)
      for (var l = 1; l <= c.maxLevel; l++) item(itemValue(c.id, l)),
    for (final g in generatorDefs) generator(g.id),
    check,
  ];

  /// Kasaba ekranının yükleyeceği görseller.
  static List<String> get townImages => {
    townGrass,
    townGrassAlt,
    townSand,
    townSandAlt,
    townWater,
    townForest,
    townForestAlt,
    townGrove,
    townRuin,
    townTree1,
    townTree2,
    townPine,
    townBush,
    star,
    for (final b in buildings) b.sprite,
  }.toList();

  /// Projedeki bütün görseller (test, varlık kontrolü için).
  static List<String> get allImages =>
      {...gameImages, ...townImages, coin, starOutline}.toList();
}
