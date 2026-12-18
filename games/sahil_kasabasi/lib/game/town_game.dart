import 'dart:async';
import 'dart:ui';

import 'package:flame/components.dart';
import 'package:flame/events.dart';
import 'package:flame/game.dart';

import '../assets.dart';
import '../components/building_component.dart';
import '../components/native_sprite.dart';
import '../components/town_ground.dart';
import '../components/town_marker.dart';
import '../config/palette.dart';
import '../config/town_config.dart';
import '../levels/town.dart';
import '../levels/town_map.dart';
import '../state/game_event.dart';
import '../state/game_state.dart';
import '../systems/town_camera.dart';

/// Kasaba haritası: karoları, süsleri ve yapıları yükler; onarım olayında
/// efekti oynatır ve kamerayı sıradaki yapıya götürür.
class TownGame extends FlameGame with ScrollDetector {
  TownGame({
    required this.state,
    required this.onBuildingTap,
    required this.devicePixelRatio,
  });

  final GameState state;

  /// Ekranın piksel yoğunluğu; keskin kalınabilecek en yakın zoomu belirler.
  double devicePixelRatio;
  final void Function(BuildingDef) onBuildingTap;

  final _buildings = <String, BuildingComponent>{};
  late final TownCamera _camera;
  late final TownMarker _marker;
  StreamSubscription<GameEvent>? _sub;
  bool _ready = false;

  @override
  Color backgroundColor() => Palette.townSea;

  static Vector2 _toWorld(double col, double row) =>
      Vector2(col + 0.5, row + 0.5) * TownConfig.tileSize;

  @override
  Future<void> onLoad() async {
    await images.loadAll(Assets.townImages);
    const map = townMap;
    final mapSize =
        Vector2(map.cols.toDouble(), map.rowCount.toDouble()) *
        TownConfig.tileSize;
    _camera = TownCamera(camera, mapSize, devicePixelRatio);
    world.add(TownGround(map, _camera));

    for (var r = 0; r < map.decor.length; r++) {
      final row = map.decor[r];
      for (var c = 0; c < row.length; c++) {
        final sprite = map.decorLegend[row[c]];
        if (sprite == null) continue;
        final cell = TownConfig.tileSize / map.decorDensity;
        final center = Vector2(c + 0.5, r + 0.5) * cell;
        world.add(nativeSprite(images.fromCache(sprite), center));
      }
    }
    for (final d in map.extras) {
      world.add(
        nativeSprite(images.fromCache(d.sprite), _toWorld(d.col, d.row)),
      );
    }

    _marker = TownMarker();
    world.add(_marker);
    for (final b in buildings) {
      final spot = map.spots[b.id]!;
      final center = _toWorld(spot.col, spot.row);
      final c = BuildingComponent(
        def: b,
        state: state,
        onTap: onBuildingTap,
        center: center,
      )..priority = center.y.round();
      _buildings[b.id] = c;
      world.add(c);
    }

    _refreshMarker();
    _camera.reset(_focusTarget);
    _ready = true;
    _sub = state.events.listen(_onEvent);
  }

  /// Sıradaki yapı; kasaba bittiyse harita ortası.
  Vector2 get _focusTarget {
    final next = state.currentBuilding;
    return next != null ? _buildings[next.id]!.position : _camera.mapSize / 2;
  }

  void _refreshMarker() {
    final next = state.currentBuilding;
    if (next == null) {
      _marker.isVisible = false;
    } else {
      final b = _buildings[next.id]!;
      _marker
        ..placeUnder(b.position)
        ..priority = b.priority - 1;
    }
  }

  void _onEvent(GameEvent e) {
    if (e is! BuildingRepaired) return;
    _buildings[e.buildingId]?.playRepair(completed: e.completed);
    _refreshMarker();
    if (e.completed && state.currentBuilding != null) {
      add(
        TimerComponent(
          period: TownConfig.nextFocusDelay,
          removeOnFinish: true,
          onTick: () => _camera.focus(_focusTarget),
        ),
      );
    }
  }

  @override
  void onGameResize(Vector2 size) {
    super.onGameResize(size);
    if (_ready) {
      _camera
        ..devicePixelRatio = devicePixelRatio
        ..fitBounds();
    }
  }

  @override
  void onScroll(PointerScrollInfo info) =>
      _camera.wheel(info.scrollDelta.global.y);

  @override
  void onRemove() {
    _sub?.cancel();
    super.onRemove();
  }
}
