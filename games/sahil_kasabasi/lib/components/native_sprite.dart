import 'dart:ui';

import 'package:flame/components.dart';

import '../config/town_config.dart';

/// Görselin kendi piksel ölçüsündeki dünya boyu. Kasabada her şey bu boyla
/// çizilir; elle büyütülen görsel bulanıklaşacağı için izin verilmez.
Vector2 nativeSize(Image image) =>
    Vector2(image.width.toDouble(), image.height.toDouble()) *
    TownConfig.worldPerPx;

/// Merkezine yerleşen, yerel boyda süs.
SpriteComponent nativeSprite(Image image, Vector2 center) => SpriteComponent(
  sprite: Sprite(image),
  position: center,
  size: nativeSize(image),
  anchor: Anchor.center,
  priority: center.y.round(),
);
