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

  // Kasaba haritası. Karolar TownConfig.sourceTilePx boyunda olmalı (test
  // denetler); düşük çözünürlüklü görsel büyütülünce bulanıklaşır.
  static const townBeach = 'town/beach.png';
  static const townWater = 'town/water.png';
  static const townRuin = 'town/ruin.png';
  static const townTree = 'town/tree.png';
  static const townPine = 'town/pine.png';
  static const townBush = 'town/bush.png';
  static const townPalm = 'town/palm.png';
  static const townPalmSmall = 'town/palm_small.png';
  static const townShip = 'town/ship.png';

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
    townBeach,
    townWater,
    townRuin,
    townTree,
    townPine,
    townBush,
    townPalm,
    townPalmSmall,
    townShip,
    star,
    for (final b in buildings) b.sprite,
  }.toList();

  /// Projedeki bütün görseller (test, varlık kontrolü için).
  static List<String> get allImages =>
      {...gameImages, ...townImages, coin, starOutline}.toList();
}
