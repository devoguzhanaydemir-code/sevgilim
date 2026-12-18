import 'dart:math';
import 'dart:typed_data';
import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:sahil_kasabasi/assets.dart';
import 'package:sahil_kasabasi/config/game_config.dart';
import 'package:sahil_kasabasi/config/town_config.dart';
import 'package:sahil_kasabasi/levels/items.dart';
import 'package:sahil_kasabasi/levels/player_levels.dart';
import 'package:sahil_kasabasi/levels/start_board.dart';
import 'package:sahil_kasabasi/levels/town.dart';
import 'package:sahil_kasabasi/levels/town_map.dart';

/// levels/ altındaki veri dosyalarında yazım hatası ya da eksik asset
/// oyun açılmadan burada yakalanır.
void main() {
  test('kimlikler benzersiz', () {
    expect(itemChains.map((c) => c.id).toSet().length, itemChains.length);
    expect(generatorDefs.map((g) => g.id).toSet().length, generatorDefs.length);
    expect(buildings.map((b) => b.id).toSet().length, buildings.length);
  });

  test('zincir kimliğinde ayraç yok, üretici zinciri var', () {
    for (final c in itemChains) {
      expect(c.id.contains('_'), isFalse, reason: c.id);
      expect(c.levelNames, isNotEmpty, reason: c.id);
    }
    for (final g in generatorDefs) {
      expect(chainById(g.chainId), isNotNull, reason: g.id);
      expect(g.weights, isNotEmpty, reason: g.id);
      expect(g.weights.every((w) => w >= 0), isTrue, reason: g.id);
    }
  });

  test('yapıların açtığı üretici tanımlı ve bedeller pozitif', () {
    for (final b in buildings) {
      expect(b.stepCosts, isNotEmpty, reason: b.id);
      expect(b.stepCosts.every((c) => c > 0), isTrue, reason: b.id);
      if (b.unlocksGenerator != null) {
        expect(generatorById(b.unlocksGenerator!), isNotNull, reason: b.id);
      }
    }
  });

  test('başlangıç tahtası geçerli ve çakışmasız', () {
    final used = <int>{};
    for (final p in startBoard) {
      expect(p.col, inInclusiveRange(0, GameConfig.boardCols - 1));
      expect(p.row, inInclusiveRange(0, GameConfig.boardRows - 1));
      expect(used.add(p.row * GameConfig.boardCols + p.col), isTrue);
      if (p.generatorId != null) {
        expect(generatorById(p.generatorId!), isNotNull);
      } else {
        final chain = chainById(p.chainId!);
        expect(chain, isNotNull);
        expect(p.level, inInclusiveRange(1, chain!.maxLevel));
      }
    }
  });

  test('her görsel ve ses dosyası mevcut', () {
    for (final path in Assets.allImages) {
      expect(
        File('${Assets.imagesRoot}$path').existsSync(),
        isTrue,
        reason: path,
      );
    }
    for (final s in Assets.allSounds) {
      expect(File('${Assets.audioRoot}$s').existsSync(), isTrue, reason: s);
    }
  });

  test('seviye tablosu dolu, eşikler artan, ödüller pozitif', () {
    expect(playerLevels, isNotEmpty);
    for (var i = 0; i < playerLevels.length; i++) {
      final l = playerLevels[i];
      expect(l.xpToNext, greaterThan(0), reason: 'sv ${i + 1}');
      expect(l.rewardCoins, greaterThanOrEqualTo(0), reason: 'sv ${i + 1}');
      expect(l.rewardStars, greaterThanOrEqualTo(0), reason: 'sv ${i + 1}');
      if (i > 0) {
        expect(
          l.xpToNext,
          greaterThanOrEqualTo(playerLevels[i - 1].xpToNext),
          reason: 'sv ${i + 1}',
        );
      }
    }
  });

  test('müşteri sayısı aktif siparişten fazla', () {
    expect(customerNames.length, greaterThan(GameConfig.activeOrderCount));
  });

  test('kasaba haritası düzgün, her yapının yeri harita içinde', () {
    const map = townMap;
    expect(map.ground, isNotEmpty);
    final d = map.decorDensity;
    expect(map.decor.length, map.rowCount * d);
    for (final row in map.decor) {
      expect(row.length, map.cols * d, reason: row);
      for (final ch in row.split('')) {
        if (ch == townEmpty) continue;
        expect(map.decorLegend.containsKey(ch), isTrue, reason: ch);
      }
    }
    for (var r = 0; r < map.rowCount; r++) {
      expect(map.ground[r].length, map.cols, reason: 'zemin $r');
      for (final ch in map.ground[r].split('')) {
        expect(map.groundLegend.containsKey(ch), isTrue, reason: ch);
      }
    }
    bool inside(double col, double row) =>
        col >= 0 && col < map.cols && row >= 0 && row < map.rowCount;
    for (final b in buildings) {
      final spot = map.spots[b.id];
      expect(spot, isNotNull, reason: b.id);
      expect(inside(spot!.col, spot.row), isTrue, reason: b.id);
      // Yapının karosundaki tüm süs hücreleri boş olmalı.
      for (var dr = 0; dr < d; dr++) {
        for (var dc = 0; dc < d; dc++) {
          final ch =
              map.decor[spot.row.toInt() * d + dr][spot.col.toInt() * d + dc];
          expect(ch, townEmpty, reason: '${b.id} süsle çakışıyor');
        }
      }
    }
    for (final d in map.extras) {
      expect(inside(d.col, d.row), isTrue, reason: d.sprite);
    }
  });

  // Kasabada bulanık görsel olmasın: zemin karoları tam kaynak boyunda,
  // yapılar en az o boyda. 64 px'lik görsel eklenirse test düşer.
  test('kasaba görselleri net çözünürlükte', () {
    final px = TownConfig.sourceTilePx.toInt();
    final tiles = {...townMap.groundLegend.values.nonNulls, townMap.base};
    for (final path in tiles) {
      expect(_pngSize(path), (px, px), reason: path);
    }
    final objects = {
      for (final b in buildings) b.sprite,
      ...townMap.decorLegend.values,
      for (final d in townMap.extras) d.sprite,
      Assets.townRuin,
    };
    for (final path in objects) {
      final (w, h) = _pngSize(path);
      expect(max(w, h), greaterThanOrEqualTo(px), reason: path);
    }
  });
}

/// PNG başlığından (genişlik, yükseklik) okur.
(int, int) _pngSize(String path) {
  final bytes = File('${Assets.imagesRoot}$path').readAsBytesSync();
  final data = ByteData.sublistView(bytes);
  return (data.getUint32(16), data.getUint32(20));
}
