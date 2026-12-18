/// Eşya zincirleri ve üreticiler: veri olarak tanımlanır.
/// Yeni zincir eklemek = buraya satır + `assets/images/items/{zincir}_{seviye}.png`.
/// Kimlikler değiştirilmez: kayıtlar bu kimliklerle tutulur.
class ItemChain {
  const ItemChain({
    required this.id,
    required this.name,
    required this.levelNames,
  });

  final String id;
  final String name;
  final List<String> levelNames;

  int get maxLevel => levelNames.length;
}

class GeneratorDef {
  const GeneratorDef({
    required this.id,
    required this.name,
    required this.chainId,
    required this.weights,
  });

  final String id;
  final String name;
  final String chainId;

  /// Seviye 1, 2, 3... için çıkma ağırlıkları.
  final List<int> weights;
}

const itemChains = <ItemChain>[
  ItemChain(
    id: 'fish',
    name: 'Balık',
    levelNames: [
      'Hamsi',
      'İstavrit',
      'Sardalya',
      'Çipura',
      'Levrek',
      'Lüfer',
      'Orkinos',
    ],
  ),
  ItemChain(
    id: 'tool',
    name: 'Alet',
    levelNames: [
      'Tornavida',
      'Çekiç',
      'İngiliz anahtarı',
      'Testere',
      'Balta',
      'Matkap',
    ],
  ),
  ItemChain(
    id: 'cafe',
    name: 'Kafe',
    levelNames: [
      'Su bardağı',
      'Kupa',
      'Çaydanlık',
      'Kahve demliği',
      'Blender',
      'Kahve makinesi',
    ],
  ),
];

const generatorDefs = <GeneratorDef>[
  GeneratorDef(
    id: 'boat',
    name: 'Balıkçı teknesi',
    chainId: 'fish',
    weights: [70, 25, 5],
  ),
  GeneratorDef(
    id: 'toolbox',
    name: 'Alet çantası',
    chainId: 'tool',
    weights: [70, 25, 5],
  ),
  GeneratorDef(
    id: 'bell',
    name: 'Kafe tezgâhı',
    chainId: 'cafe',
    weights: [70, 25, 5],
  ),
];

ItemChain? chainById(String id) {
  for (final c in itemChains) {
    if (c.id == id) return c;
  }
  return null;
}

GeneratorDef? generatorById(String id) {
  for (final g in generatorDefs) {
    if (g.id == id) return g;
  }
  return null;
}
