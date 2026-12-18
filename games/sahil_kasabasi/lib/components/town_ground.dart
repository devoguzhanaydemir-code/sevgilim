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

  @override
  Future<void> onLoad() async {
    final images = findGame()!.images;
    final tile = Vector2.all(TownConfig.tileSize);
    for (var r = 0; r < map.rowCount; r++) {
      for (var c = 0; c < map.cols; c++) {
        final sprite = map.legend[map.rows[r][c]]!;
        add(
          SpriteComponent(
            sprite: Sprite(images.fromCache(sprite)),
            position: Vector2(c.toDouble(), r.toDouble()) * TownConfig.tileSize,
            size: tile + Vector2.all(TownConfig.tileOverlap),
          ),
        );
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
