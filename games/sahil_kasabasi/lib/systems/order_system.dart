import 'dart:math';

import '../config/game_config.dart';
import '../levels/items.dart';
import '../levels/start_board.dart';
import '../state/cell_value.dart';
import '../state/order.dart';

/// İlerlemeye ve açık zincirlere göre yeni sipariş üretir.
/// [chainIds] boş olmamalı.
Order generateOrder({
  required Random rng,
  required int progress,
  required List<String> chainIds,
  required Set<String> busyCustomers,
}) {
  final maxLevelByProgress =
      GameConfig.orderBaseMaxLevel +
      progress ~/ GameConfig.orderProgressPerLevel;
  final count =
      progress >= GameConfig.orderSecondItemFromProgress && rng.nextBool()
      ? 2
      : 1;

  final items = <String>[];
  var levelSum = 0;
  for (var i = 0; i < count; i++) {
    final chain = chainById(chainIds[rng.nextInt(chainIds.length)])!;
    final maxLevel = min(chain.maxLevel, maxLevelByProgress);
    final level = max(1, maxLevel - rng.nextInt(GameConfig.orderLevelSpread));
    items.add(itemValue(chain.id, level));
    levelSum += level;
  }

  final free = customerNames.where((n) => !busyCustomers.contains(n)).toList();
  final pool = free.isEmpty ? customerNames : free;

  return Order(
    customer: pool[rng.nextInt(pool.length)],
    items: items,
    coins: levelSum * GameConfig.orderCoinPerLevel,
    stars: levelSum >= GameConfig.bigOrderLevelSum
        ? GameConfig.bigOrderStars
        : GameConfig.smallOrderStars,
  );
}

/// Siparişin her eşyası için ayrı bir hücre bulur; eksik varsa null.
List<int>? findCells(List<String?> cells, List<String> items) {
  final used = <int>{};
  for (final item in items) {
    var found = -1;
    for (var i = 0; i < cells.length; i++) {
      if (cells[i] == item && !used.contains(i)) {
        found = i;
        break;
      }
    }
    if (found < 0) return null;
    used.add(found);
  }
  return used.toList();
}
