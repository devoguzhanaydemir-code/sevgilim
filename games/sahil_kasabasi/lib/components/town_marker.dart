import 'dart:ui';

import 'package:flame/components.dart';
import 'package:flame/effects.dart';

import '../config/palette.dart';
import '../config/town_config.dart';

/// Sıradaki onarılacak yapının altında atan halka.
class TownMarker extends PositionComponent with HasVisibility {
  TownMarker()
    : super(
        size:
            Vector2(TownConfig.markerWidth, TownConfig.markerHeight) *
            TownConfig.tileSize,
        anchor: Anchor.center,
      );

  static final _fill = Paint()..color = Palette.townMarkerFill;
  static final _stroke = Paint()
    ..color = Palette.townMarker
    ..style = PaintingStyle.stroke
    ..strokeWidth = TownConfig.markerStroke;

  @override
  Future<void> onLoad() async {
    isVisible = false;
    add(
      ScaleEffect.to(
        Vector2.all(TownConfig.markerPulseScale),
        EffectController(
          duration: TownConfig.markerPulseSeconds,
          alternate: true,
          infinite: true,
        ),
      ),
    );
  }

  /// Yapı merkezine göre ayağının altına yerleşir.
  void placeUnder(Vector2 buildingCenter) {
    isVisible = true;
    position =
        buildingCenter +
        Vector2(0, TownConfig.markerOffsetY * TownConfig.tileSize);
  }

  @override
  void render(Canvas canvas) {
    final r = size.toRect();
    canvas
      ..drawOval(r, _fill)
      ..drawOval(r, _stroke);
  }
}
