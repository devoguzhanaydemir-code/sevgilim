/// Kasabadaki onarılacak yapılar, sırayla açılır.
/// Yeni yapı eklemek = listeye satır eklemek.
class BuildingDef {
  const BuildingDef({
    required this.id,
    required this.name,
    required this.description,
    required this.sprite,
    required this.stepCosts,
    this.unlocksGenerator,
  });

  final String id;
  final String name;
  final String description;

  /// assets/images/ altındaki yol.
  final String sprite;

  /// Her onarım adımının yıldız bedeli.
  final List<int> stepCosts;

  /// Yapı tamamlanınca tahtaya gelen üretici.
  final String? unlocksGenerator;
}

const buildings = <BuildingDef>[
  BuildingDef(
    id: 'pier',
    name: 'İskele',
    description: 'Teknelerin yanaştığı ahşap iskele.',
    sprite: 'town/tile_76.png',
    stepCosts: [1, 2, 2],
  ),
  BuildingDef(
    id: 'cafe',
    name: 'Sahil Kafesi',
    description: 'Tamamlanınca kafe tezgâhı tahtaya gelir.',
    sprite: 'items/cafe_6.png',
    stepCosts: [2, 3, 3],
    unlocksGenerator: 'bell',
  ),
  BuildingDef(
    id: 'harbor',
    name: 'Balıkçı Barınağı',
    description: 'Büyük teknelerin güvenli limanı.',
    sprite: 'town/ship.png',
    stepCosts: [3, 4, 4],
  ),
  BuildingDef(
    id: 'garden',
    name: 'Palmiye Bahçesi',
    description: 'Gölgesinde dinlenilen yeşil köşe.',
    sprite: 'town/tile_71.png',
    stepCosts: [4, 4, 5],
  ),
  BuildingDef(
    id: 'lighthouse',
    name: 'Kayalık Fener',
    description: 'Kasabanın en yüksek noktası, son onarım.',
    sprite: 'town/tile_49.png',
    stepCosts: [5, 6, 6],
  ),
];
