import 'dart:math';

import 'package:flutter_test/flutter_test.dart';
import 'package:sahil_kasabasi/config/game_config.dart';
import 'package:sahil_kasabasi/levels/player_levels.dart';
import 'package:sahil_kasabasi/levels/town.dart';
import 'package:sahil_kasabasi/state/game_event.dart';
import 'package:sahil_kasabasi/state/cell_value.dart';
import 'package:sahil_kasabasi/state/game_state.dart';

void main() {
  var now = 0;
  setUp(() => now = 0);

  GameState fresh() =>
      GameState(random: Random(1), clock: () => now)..newGame();

  /// Kaydı gerçek yükleme yolundan (ayıklama dahil) geçirir.
  GameState loaded(Map<String, dynamic> json) =>
      GameState(random: Random(2), clock: () => now)..restoreFrom(json);

  /// Yeni oyunun kaydına [put] hücrelerini yazıp yükler.
  GameState withCells(Map<int, String?> put, {int? stars}) {
    final json = fresh().toJson();
    final cells = (json['cells'] as List).cast<String?>().toList();
    put.forEach((i, v) => cells[i] = v);
    json['cells'] = cells;
    if (stars != null) json['stars'] = stars;
    return loaded(json);
  }

  List<int> emptyCells(GameState s) => [
    for (var i = 0; i < s.cellCount; i++)
      if (s.cellAt(i) == null) i,
  ];

  test('aynı iki eşya birleşir, farklılar yer değiştirir', () {
    final s = fresh();
    final a = s.cells.indexOf('fish_1');
    final b = s.cells.lastIndexOf('fish_1');
    expect(s.move(a, b), MoveResult.merged);
    expect(s.cellAt(b), 'fish_2');
    expect(s.cellAt(a), isNull);

    final t = s.cells.indexOf('tool_1');
    expect(s.move(t, b), MoveResult.swapped);
    expect(s.cellAt(b), 'tool_1');
    expect(s.cellAt(t), 'fish_2');
  });

  test('en yüksek seviye birleşmez', () {
    final e = emptyCells(fresh());
    final s = withCells({e[0]: 'fish_7', e[1]: 'fish_7'});
    expect(s.move(e[0], e[1]), MoveResult.swapped);
    expect(s.cellAt(e[1]), 'fish_7');
  });

  test('üretici hakkı biter, süre dolunca yenilenir', () {
    final s = fresh();
    final gen = s.cells.indexOf(generatorValue('boat'));
    for (var i = 0; i < GameConfig.generatorCharges; i++) {
      s.tapCell(gen);
    }
    expect(s.chargesOf('boat'), 0);
    expect(s.cooldownLeftSeconds('boat'), GameConfig.generatorCooldownSeconds);

    final before = s.cells.where((c) => c != null).length;
    s.tapCell(gen);
    expect(s.cells.where((c) => c != null).length, before);

    now += GameConfig.generatorCooldownSeconds * 1000;
    expect(s.chargesOf('boat'), GameConfig.generatorCharges);
  });

  test('sipariş teslim edilince ödül gelir, yenisi eklenir', () {
    final base = fresh();
    final e = emptyCells(base);
    final items = base.orders.first.items;
    final s = withCells({
      for (var k = 0; k < items.length; k++) e[k]: items[k],
    });
    final o = s.orders.first;
    final coins = s.coins;
    final stars = s.stars;
    expect(s.canFulfill(o), isTrue);
    s.fulfill(0);
    expect(s.coins, coins + o.coins);
    expect(s.stars, stars + o.stars);
    expect(s.orders.length, GameConfig.activeOrderCount);
  });

  test('yapılar sırayla onarılır, kafe bitince tezgâh gelir', () {
    final s = withCells({}, stars: 100);
    final cafe = buildings.firstWhere((b) => b.id == 'cafe');
    expect(s.repair(cafe), isFalse); // önce iskele

    while (s.currentBuilding?.id != 'cafe') {
      expect(s.repair(s.currentBuilding!), isTrue);
    }
    while (!s.isComplete(cafe)) {
      expect(s.repair(cafe), isTrue);
    }
    expect(s.cells.contains(generatorValue('bell')), isTrue);
  });

  test('birleşme XP verir, eşikte seviye atlar ve ödül gelir', () {
    final e = emptyCells(fresh());
    final def = levelDef(1);
    // fish_4 + fish_4 -> fish_5 : 5 XP. Eşiği aşacak kadar çift koy.
    final pairs = (def.xpToNext / 5).ceil();
    final put = <int, String?>{};
    for (var k = 0; k < pairs * 2; k++) {
      put[e[k]] = 'fish_4';
    }
    final s = withCells(put);
    final events = <Object>[];
    s.events.listen(events.add);
    final coins = s.coins;
    final stars = s.stars;

    for (var k = 0; k < pairs; k++) {
      expect(s.move(e[2 * k], e[2 * k + 1]), MoveResult.merged);
    }
    expect(s.playerLevel, 2);
    expect(s.xp, pairs * 5 - def.xpToNext);
    expect(s.coins, coins + def.rewardCoins);
    expect(s.stars, stars + def.rewardStars);
    expect(events.whereType<PlayerLeveledUp>().single.level, 2);
  });

  test('seviye ve XP kayıttan geri gelir', () {
    final json = fresh().toJson()
      ..['level'] = 4
      ..['xp'] = 12;
    final s = loaded(json);
    expect(s.playerLevel, 4);
    expect(s.xp, 12);
  });

  test('bozuk ve eski kayıt ayıklanır', () {
    final json = fresh().toJson();
    final cells = (json['cells'] as List).cast<String?>().toList();
    cells[0] = 'silinmis_3';
    cells[1] = 'gen:yok';
    json['cells'] = cells;
    json['buildings'] = {'pier': 99, 'eski_yapi': 2};
    json['generators'] = {
      'yok': {'c': 1, 'u': 0},
    };
    json['orders'] = [
      {
        'customer': 'X',
        'items': ['silinmis_1'],
        'coins': 1,
        'stars': 1,
      },
    ];

    final s = loaded(json);
    expect(s.cellAt(0), isNull);
    expect(s.cellAt(1), isNull);
    expect(s.stepsOf(buildings.first), buildings.first.stepCosts.length);
    expect(s.orders.every((o) => o.items.every(isValidValue)), isTrue);
    expect(s.orders.length, GameConfig.activeOrderCount);
  });

  test('tahta boyu değişse de örtüşen hücreler korunur', () {
    final json = fresh().toJson();
    const oldCols = GameConfig.boardCols + 1;
    final old = List<String?>.filled(oldCols * GameConfig.boardRows, null);
    old[oldCols * 2 + 3] = 'tool_4'; // (3,2) korunur
    old[oldCols - 1] = 'tool_4'; // taşan sütun atılır
    json['cols'] = oldCols;
    json['cells'] = old;

    final s = loaded(json);
    expect(s.cellAt(2 * GameConfig.boardCols + 3), 'tool_4');
    expect(s.cells.where((c) => c == 'tool_4').length, 1);
  });
}
