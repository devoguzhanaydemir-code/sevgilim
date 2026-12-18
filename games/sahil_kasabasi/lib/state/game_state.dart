import 'dart:async';
import 'dart:math';

import 'package:flutter/foundation.dart';

import '../config/game_config.dart';
import '../levels/items.dart';
import '../levels/player_levels.dart';
import '../levels/start_board.dart';
import '../levels/town.dart';
import '../systems/merge_rules.dart';
import '../systems/order_system.dart';
import '../systems/spawn_system.dart';
import 'cell_value.dart';
import 'game_event.dart';
import 'order.dart';
import 'save_repository.dart';

enum MoveResult { none, moved, merged, swapped }

class _GeneratorStatus {
  const _GeneratorStatus(this.charges, this.cooldownUntilMs);

  final int charges;
  final int cooldownUntilMs;
}

/// Oyunun tek doğruluk kaynağı. Dışarıya yalnız okunur görünüm verir;
/// değişiklik sadece metotlarla yapılır, sonra dinleyiciler uyarılır.
class GameState extends ChangeNotifier {
  GameState({Random? random, int Function()? clock, this._save})
    : _rng = random ?? Random(),
      _clock = clock ?? (() => DateTime.now().millisecondsSinceEpoch);

  static const cols = GameConfig.boardCols;
  static const rows = GameConfig.boardRows;

  final Random _rng;
  final int Function() _clock;
  SaveRepository? _save;
  final _events = StreamController<GameEvent>.broadcast(sync: true);

  List<String?> _cells = List.filled(cols * rows, null);
  int _coins = GameConfig.startCoins;
  int _stars = GameConfig.startStars;
  int _playerLevel = GameConfig.startPlayerLevel;
  int _xp = 0;
  final Map<String, int> _buildingSteps = {};
  final Map<String, _GeneratorStatus> _generators = {};
  final List<String> _pendingGenerators = [];
  final List<Order> _orders = [];
  int? _selectedCell;

  // ---------- Okuma ----------

  Stream<GameEvent> get events => _events.stream;
  List<String?> get cells => List.unmodifiable(_cells);
  String? cellAt(int i) => _cells[i];
  int get cellCount => _cells.length;
  int get coins => _coins;
  int get stars => _stars;
  int get playerLevel => _playerLevel;

  /// Mevcut seviyede biriken XP.
  int get xp => _xp;

  /// Sonraki seviyeye gereken toplam XP.
  int get xpToNext => levelDef(_playerLevel).xpToNext;
  List<Order> get orders => List.unmodifiable(_orders);
  int? get selectedCell => _selectedCell;
  bool get hasPendingGenerator => _pendingGenerators.isNotEmpty;

  // ---------- Kurulum ve kayıt ----------

  /// Kaydı yükler; yoksa ya da okunamazsa yeni oyun başlatır.
  Future<void> load() async {
    _save ??= await SaveRepository.open();
    final j = _save!.read();
    if (j == null) {
      newGame();
      return;
    }
    try {
      restoreFrom(j);
    } catch (_) {
      newGame();
    }
  }

  /// Kayıt verisinden yükler (ayıklama dahil). [load] bunu kullanır.
  @visibleForTesting
  void restoreFrom(Map<String, dynamic> json) {
    _restore(json);
    notifyListeners();
  }

  void newGame() {
    _cells = List.filled(cols * rows, null);
    for (final p in startBoard) {
      _cells[p.row * cols + p.col] = p.generatorId != null
          ? generatorValue(p.generatorId!)
          : itemValue(p.chainId!, p.level);
    }
    _coins = GameConfig.startCoins;
    _stars = GameConfig.startStars;
    _playerLevel = GameConfig.startPlayerLevel;
    _xp = 0;
    _buildingSteps.clear();
    _generators.clear();
    _pendingGenerators.clear();
    _orders.clear();
    _selectedCell = null;
    _fillOrders();
    _changed();
  }

  Map<String, dynamic> toJson() => {
    'cols': cols,
    'rows': rows,
    'cells': _cells,
    'coins': _coins,
    'stars': _stars,
    'level': _playerLevel,
    'xp': _xp,
    // Yalnız okuma için: site (static/js/devam.js) seviye çubuğunu çizer.
    'xpToNext': xpToNext,
    'buildings': _buildingSteps,
    'generators': {
      for (final e in _generators.entries)
        e.key: {'c': e.value.charges, 'u': e.value.cooldownUntilMs},
    },
    'pending': _pendingGenerators,
    'orders': [for (final o in _orders) o.toJson()],
  };

  /// Eski ya da bozuk kayıtları ayıklayarak yükler:
  /// tahta boyu değiştiyse örtüşen hücreler korunur, tanınmayan eşya,
  /// üretici, yapı ve siparişler atılır.
  void _restore(Map<String, dynamic> j) {
    final savedCols = j['cols'] as int? ?? cols;
    final saved = (j['cells'] as List).cast<String?>();
    _cells = List.filled(cols * rows, null);
    for (var i = 0; i < saved.length; i++) {
      final c = i % savedCols;
      final r = i ~/ savedCols;
      final v = saved[i];
      if (c >= cols || r >= rows || v == null || !isValidValue(v)) continue;
      _cells[r * cols + c] = v;
    }

    _coins = j['coins'] as int? ?? GameConfig.startCoins;
    _stars = j['stars'] as int? ?? GameConfig.startStars;
    _playerLevel = max(
      GameConfig.startPlayerLevel,
      j['level'] as int? ?? GameConfig.startPlayerLevel,
    );
    _xp = (j['xp'] as int? ?? 0).clamp(0, xpToNext - 1);

    _buildingSteps.clear();
    final steps = (j['buildings'] as Map?)?.cast<String, int>() ?? {};
    for (final b in buildings) {
      final s = steps[b.id];
      if (s != null) _buildingSteps[b.id] = s.clamp(0, b.stepCosts.length);
    }

    _generators.clear();
    ((j['generators'] as Map?) ?? {}).forEach((k, v) {
      if (generatorById(k as String) == null) return;
      final m = v as Map;
      _generators[k] = _GeneratorStatus(m['c'] as int, m['u'] as int);
    });

    _pendingGenerators
      ..clear()
      ..addAll(
        ((j['pending'] as List?) ?? const []).cast<String>().where(
          (id) => generatorById(id) != null,
        ),
      );

    _orders
      ..clear()
      ..addAll(
        [
          for (final o in (j['orders'] as List?) ?? const [])
            Order.fromJson((o as Map).cast<String, dynamic>()),
        ].where((o) => o.items.every(isValidValue)),
      );

    _selectedCell = null;
    _placePendingGenerators();
    _fillOrders();
  }

  void _changed({bool save = true}) {
    notifyListeners();
    if (save) _save?.scheduleWrite(toJson);
  }

  @override
  void dispose() {
    _save?.dispose();
    _events.close();
    super.dispose();
  }

  // ---------- Tahta ----------

  void tapCell(int i) {
    final v = _cells[i];
    _selectedCell = v == null ? null : i;
    final gen = v == null ? null : generatorOf(v);
    if (gen == null) {
      _changed(save: false);
      return;
    }
    _produce(i, gen);
    _changed();
  }

  void _produce(int cell, GeneratorDef gen) {
    final charges = chargesOf(gen.id);
    if (charges <= 0) {
      _events.add(GeneratorEmpty(cell));
      return;
    }
    final target = nearestEmptyCell(_cells, cell, cols);
    if (target == null) {
      _events.add(const BoardFull());
      return;
    }
    _cells[target] = itemValue(gen.chainId, rollLevel(gen.weights, _rng));
    final left = charges - 1;
    _generators[gen.id] = _GeneratorStatus(
      left,
      left == 0 ? _clock() + GameConfig.generatorCooldownSeconds * 1000 : 0,
    );
    _events.add(GeneratorTapped(cell));
    _events.add(ItemSpawned(cell, target));
  }

  MoveResult move(int from, int to) {
    if (from == to || to < 0 || to >= _cells.length) return MoveResult.none;
    final a = _cells[from];
    if (a == null) return MoveResult.none;
    final b = _cells[to];
    _selectedCell = to;

    final MoveResult result;
    final merged = b == null ? null : mergeResult(a, b);
    if (b == null) {
      _cells[to] = a;
      _cells[from] = null;
      _events.add(ItemMoved(from, to));
      result = MoveResult.moved;
    } else if (merged != null) {
      _cells[to] = merged;
      _cells[from] = null;
      _events.add(ItemsMerged(to));
      _addXp(parseItem(merged)!.level * GameConfig.xpPerMergeLevel);
      result = MoveResult.merged;
    } else {
      _cells[to] = a;
      _cells[from] = b;
      _events.add(ItemsSwapped(from, to));
      result = MoveResult.swapped;
    }
    _placePendingGenerators();
    _changed();
    return result;
  }

  int sellValue(String value) {
    final info = parseItem(value);
    return info == null ? 0 : info.level * GameConfig.sellCoinPerLevel;
  }

  void sellSelected() {
    final i = _selectedCell;
    if (i == null) return;
    final v = _cells[i];
    if (v == null || isGeneratorValue(v)) return;
    _coins += sellValue(v);
    _cells[i] = null;
    _selectedCell = null;
    _events.add(ItemSold(i));
    _placePendingGenerators();
    _changed();
  }

  // ---------- Üreticiler ----------

  /// Kalan üretim hakkı. Bekleme bittiyse dolu sayılır (durum değişmez).
  int chargesOf(String generatorId) {
    final st = _generators[generatorId];
    if (st == null) return GameConfig.generatorCharges;
    if (st.charges == 0 && _clock() >= st.cooldownUntilMs) {
      return GameConfig.generatorCharges;
    }
    return st.charges;
  }

  /// Bekleme süresinde kalan saniye; hakkı varsa 0.
  int cooldownLeftSeconds(String generatorId) {
    if (chargesOf(generatorId) > 0) return 0;
    final ms = _generators[generatorId]!.cooldownUntilMs - _clock();
    return max(0, (ms / 1000).ceil());
  }

  bool rechargeGenerator(String generatorId) {
    if (chargesOf(generatorId) > 0) return false;
    if (_coins < GameConfig.rechargeCoinCost) return false;
    _coins -= GameConfig.rechargeCoinCost;
    _generators.remove(generatorId);
    _changed();
    return true;
  }

  List<String> get _unlockedChains => [
    for (final g in generatorDefs)
      if (_cells.contains(generatorValue(g.id))) g.chainId,
  ];

  void _placePendingGenerators() {
    final center = (rows ~/ 2) * cols + cols ~/ 2;
    while (_pendingGenerators.isNotEmpty) {
      final target = nearestEmptyCell(_cells, center, cols);
      if (target == null) return;
      _cells[target] = generatorValue(_pendingGenerators.removeAt(0));
    }
  }

  // ---------- Siparişler ----------

  void _fillOrders() {
    final chains = _unlockedChains;
    if (chains.isEmpty) return;
    while (_orders.length < GameConfig.activeOrderCount) {
      _orders.add(
        generateOrder(
          rng: _rng,
          playerLevel: _playerLevel,
          chainIds: chains,
          busyCustomers: {for (final o in _orders) o.customer},
        ),
      );
    }
  }

  bool canFulfill(Order o) => findCells(_cells, o.items) != null;

  bool isNeeded(String value) => _orders.any((o) => o.items.contains(value));

  void fulfill(int index) {
    if (index < 0 || index >= _orders.length) return;
    final o = _orders[index];
    final found = findCells(_cells, o.items);
    if (found == null) return;
    for (final c in found) {
      _cells[c] = null;
    }
    if (found.contains(_selectedCell)) _selectedCell = null;
    _coins += o.coins;
    _stars += o.stars;
    _orders.removeAt(index);
    _events.add(const OrderCompleted());
    _addXp(orderLevelSum(o) * GameConfig.xpPerOrderLevel);
    _placePendingGenerators();
    _fillOrders();
    _changed();
  }

  // ---------- Oyuncu seviyesi ----------

  /// XP ekler; eşik aşıldıkça seviye atlar, ödül verir, olay yayınlar.
  void _addXp(int amount) {
    _xp += amount;
    while (_xp >= xpToNext) {
      final def = levelDef(_playerLevel);
      _xp -= def.xpToNext;
      _playerLevel++;
      _coins += def.rewardCoins;
      _stars += def.rewardStars;
      _events.add(
        PlayerLeveledUp(
          level: _playerLevel,
          rewardCoins: def.rewardCoins,
          rewardStars: def.rewardStars,
        ),
      );
    }
  }

  // ---------- Kasaba ----------

  int stepsOf(BuildingDef b) => _buildingSteps[b.id] ?? 0;

  bool isComplete(BuildingDef b) => stepsOf(b) >= b.stepCosts.length;

  /// Sıradaki onarılabilir yapı (liste sırasıyla); hepsi bittiyse null.
  BuildingDef? get currentBuilding {
    for (final b in buildings) {
      if (!isComplete(b)) return b;
    }
    return null;
  }

  bool get townCompleted => currentBuilding == null;

  bool repair(BuildingDef b) {
    if (currentBuilding?.id != b.id) return false;
    final cost = b.stepCosts[stepsOf(b)];
    if (_stars < cost) return false;
    _stars -= cost;
    _buildingSteps[b.id] = stepsOf(b) + 1;
    final done = isComplete(b);
    if (done && b.unlocksGenerator != null) {
      _pendingGenerators.add(b.unlocksGenerator!);
      _placePendingGenerators();
    }
    _events.add(BuildingRepaired(b.id, completed: done));
    _changed();
    return true;
  }
}
