/// Oyuncu seviye tablosu: veri olarak tanımlanır.
/// Yeni seviye eklemek = listeye satır. Tablo bitince son satır tekrarlanır.
class PlayerLevelDef {
  const PlayerLevelDef({
    required this.xpToNext,
    required this.rewardCoins,
    required this.rewardStars,
  });

  /// Bu seviyeden bir sonrakine geçmek için gereken XP.
  final int xpToNext;

  /// Bu seviyeden bir sonrakine geçince verilen ödül.
  final int rewardCoins;
  final int rewardStars;
}

/// İndeks 0 = seviye 1.
const playerLevels = <PlayerLevelDef>[
  PlayerLevelDef(xpToNext: 20, rewardCoins: 10, rewardStars: 1),
  PlayerLevelDef(xpToNext: 35, rewardCoins: 15, rewardStars: 1),
  PlayerLevelDef(xpToNext: 50, rewardCoins: 20, rewardStars: 1),
  PlayerLevelDef(xpToNext: 70, rewardCoins: 25, rewardStars: 2),
  PlayerLevelDef(xpToNext: 90, rewardCoins: 30, rewardStars: 1),
  PlayerLevelDef(xpToNext: 115, rewardCoins: 35, rewardStars: 2),
  PlayerLevelDef(xpToNext: 140, rewardCoins: 40, rewardStars: 2),
  PlayerLevelDef(xpToNext: 170, rewardCoins: 45, rewardStars: 2),
  PlayerLevelDef(xpToNext: 200, rewardCoins: 50, rewardStars: 3),
  PlayerLevelDef(xpToNext: 240, rewardCoins: 60, rewardStars: 3),
];

PlayerLevelDef levelDef(int level) =>
    playerLevels[(level - 1).clamp(0, playerLevels.length - 1)];
