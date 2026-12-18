/// Durum değişince yayınlanan olaylar. Oyun (animasyon) ve ses bunları dinler.
sealed class GameEvent {
  const GameEvent();
}

class ItemSpawned extends GameEvent {
  const ItemSpawned(this.from, this.to);
  final int from;
  final int to;
}

class ItemMoved extends GameEvent {
  const ItemMoved(this.from, this.to);
  final int from;
  final int to;
}

class ItemsMerged extends GameEvent {
  const ItemsMerged(this.cell);
  final int cell;
}

class ItemsSwapped extends GameEvent {
  const ItemsSwapped(this.a, this.b);
  final int a;
  final int b;
}

class ItemSold extends GameEvent {
  const ItemSold(this.cell);
  final int cell;
}

class GeneratorEmpty extends GameEvent {
  const GeneratorEmpty(this.cell);
  final int cell;
}

class BoardFull extends GameEvent {
  const BoardFull();
}

class GeneratorTapped extends GameEvent {
  const GeneratorTapped(this.cell);
  final int cell;
}

class OrderCompleted extends GameEvent {
  const OrderCompleted();
}

class PlayerLeveledUp extends GameEvent {
  const PlayerLeveledUp({
    required this.level,
    required this.rewardCoins,
    required this.rewardStars,
  });
  final int level;
  final int rewardCoins;
  final int rewardStars;
}

class BuildingRepaired extends GameEvent {
  const BuildingRepaired(this.buildingId, {required this.completed});
  final String buildingId;
  final bool completed;
}
