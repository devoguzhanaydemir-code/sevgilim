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
    sprite: 'town/pier.png',
    stepCosts: [1, 2, 2],
  ),
  BuildingDef(
    id: 'cafe',
    name: 'Sahil Kafesi',
    description: 'Tamamlanınca kafe tezgâhı tahtaya gelir.',
    sprite: 'town/cafe.png',
    stepCosts: [2, 3, 3],
    unlocksGenerator: 'bell',
  ),
  BuildingDef(
    id: 'harbor',
    name: 'Balıkçı Barınağı',
    description: 'Ağların onarıldığı balıkçı evi.',
    sprite: 'town/harbor.png',
    stepCosts: [3, 4, 4],
  ),
  BuildingDef(
    id: 'garden',
    name: 'Balık Pazarı',
    description: 'Balıkçıların tezgâh açtığı meydan.',
    sprite: 'town/market.png',
    stepCosts: [4, 4, 5],
  ),
  BuildingDef(
    id: 'lighthouse',
    name: 'Kayalık Fener',
    description: 'Kasabanın en yüksek noktası, son onarım.',
    sprite: 'town/lighthouse.png',
    stepCosts: [5, 6, 6],
  ),
];
