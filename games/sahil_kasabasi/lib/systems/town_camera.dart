import 'dart:math';

import 'package:flame/camera.dart';
import 'package:flame/components.dart';
import 'package:flame/effects.dart';
import 'package:flutter/animation.dart';

import '../config/town_config.dart';

/// Kasaba kamerası: kaydırma, yakınlaştırma, yapıya odaklanma.
/// Görüş hiçbir zaman harita dışına taşmaz.
class TownCamera {
  TownCamera(this.camera, this.mapSize, this.devicePixelRatio);

  final CameraComponent camera;
  final Vector2 mapSize;

  /// Ekran değişince güncellenir; en yakın zoom buna bağlı.
  double devicePixelRatio;
  double _scaleStartZoom = 1;

  Viewfinder get _view => camera.viewfinder;
  Vector2 get _screen => camera.viewport.virtualSize;

  /// Haritayı ekrana boşluksuz dolduran en küçük yakınlık.
  double get _fillZoom => max(_screen.x / mapSize.x, _screen.y / mapSize.y);

  /// Keskinlik sınırı; ekran haritadan büyükse doldurma önceliklidir.
  double get _maxZoom =>
      max(_fillZoom, TownConfig.sharpZoomLimit(devicePixelRatio));

  void reset(Vector2 target) {
    _view.zoom = (_fillZoom * TownConfig.startZoomFactor).clamp(
      _fillZoom,
      _maxZoom,
    );
    _view.position = _clamped(target);
  }

  /// Ekran boyu değişince yakınlığı ve konumu sınırlara geri çeker.
  void fitBounds() {
    _view.zoom = _view.zoom.clamp(_fillZoom, _maxZoom);
    _view.position = _clamped(_view.position);
  }

  /// [screenDelta] ekran pikseli cinsinden parmak hareketi.
  void pan(Vector2 screenDelta) {
    _stopFocus();
    _view.position = _clamped(_view.position - screenDelta / _view.zoom);
  }

  void scaleStart() {
    _stopFocus();
    _scaleStartZoom = _view.zoom;
  }

  void scaleUpdate(double scale, Vector2 focalDelta) {
    _setZoom(_scaleStartZoom * scale);
    pan(focalDelta);
  }

  /// Fare tekerleği: aşağı kaydırma uzaklaştırır.
  void wheel(double deltaY) {
    _stopFocus();
    _setZoom(_view.zoom * (1 - deltaY * TownConfig.wheelZoomStep));
  }

  void focus(Vector2 target) {
    _stopFocus();
    _view.add(
      MoveToEffect(
        _clamped(target),
        EffectController(
          duration: TownConfig.focusSeconds,
          curve: Curves.easeInOut,
        ),
      ),
    );
  }

  void _setZoom(double zoom) {
    _view.zoom = zoom.clamp(_fillZoom, _maxZoom);
    _view.position = _clamped(_view.position);
  }

  void _stopFocus() => _view.children.whereType<MoveToEffect>().forEach(
    (e) => e.removeFromParent(),
  );

  Vector2 _clamped(Vector2 p) {
    final half = _screen / (2 * _view.zoom);
    return Vector2(
      _axis(p.x, half.x, mapSize.x),
      _axis(p.y, half.y, mapSize.y),
    );
  }

  static double _axis(double v, double half, double size) =>
      half * 2 >= size ? size / 2 : v.clamp(half, size - half);
}
