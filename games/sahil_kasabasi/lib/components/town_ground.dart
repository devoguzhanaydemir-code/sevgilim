import 'dart:ui';

import 'package:flame/components.dart';
import 'package:flame/events.dart';

import '../config/town_config.dart';
import '../levels/town_map.dart';
import '../systems/town_camera.dart';

/// Haritanın karo zemini. Üzerindeki sürükleme ve iki parmak hareketini
/// kameraya iletir.
class TownGround extends PositionComponent with DragCallbacks, ScaleCallbacks {
  TownGround(this.map, this.camera)
    : super(
        size:
            Vector2(map.cols.toDouble(), map.rowCount.toDouble()) *
            TownConfig.tileSize,
      );

  final TownMapDef map;
  final TownCamera camera;

  late final Sprite _base;

  /// null: düz kara rengiyle boyanan hücre.
  late final List<List<Sprite?>> _tiles;
  late final Paint _land = Paint()..color = map.landColor;
  final _tileSize = Vector2.all(TownConfig.tileSize + TownConfig.tileOverlap);
  final _at = Vector2.zero();

  @override
  Future<void> onLoad() async {
    final images = findGame()!.images;
    Sprite load(String path) => Sprite(images.fromCache(path));
    _base = load(map.base);
    _tiles = [
      for (final row in map.ground)
        [
          for (final ch in row.split(''))
            switch (map.groundLegend[ch]) {
              final String path => load(path),
              null => null,
            },
        ],
    ];
  }

  /// İki geçiş: önce tüm tabanlar, sonra karolar. Tek geçişte bir sonraki
  /// karonun tabanı öncekinin taşan kenarını örter, ince çizgi kalır.
  @override
  void render(Canvas canvas) {
    _eachCell((tile) {
      if (tile == null) {
        canvas.drawRect(_at.toPositionedRect(_tileSize), _land);
      } else {
        _base.render(canvas, position: _at, size: _tileSize);
      }
    });
    _eachCell((tile) => tile?.render(canvas, position: _at, size: _tileSize));
  }

  void _eachCell(void Function(Sprite? tile) draw) {
    for (var r = 0; r < _tiles.length; r++) {
      for (var c = 0; c < _tiles[r].length; c++) {
        _at.setValues(c * TownConfig.tileSize, r * TownConfig.tileSize);
        draw(_tiles[r][c]);
      }
    }
  }

  @override
  void onDragUpdate(DragUpdateEvent event) {
    super.onDragUpdate(event);
    if (!isScaling) camera.pan(event.canvasDelta);
  }

  @override
  void onScaleStart(ScaleStartEvent event) {
    super.onScaleStart(event);
    camera.scaleStart();
  }

  @override
  void onScaleUpdate(ScaleUpdateEvent event) {
    super.onScaleUpdate(event);
    camera.scaleUpdate(event.scale, event.focalPointDelta);
  }
}
