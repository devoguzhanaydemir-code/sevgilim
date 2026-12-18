/// Kasaba ekranı: harita ölçüsü, kamera ve onarım efektleri.
/// Oranlar karo boyuna göredir.
class TownConfig {
  TownConfig._();

  /// Bir karonun dünya birimindeki boyu.
  static const double tileSize = 64;

  /// Karolar arasında ince çizgi kalmasın diye her karo bu kadar taşar.
  static const double tileOverlap = 0.5;
  static const double buildingScale = 1.35;
  static const double decorScale = 1.1;

  // Kamera: yakınlık, haritayı ekrana tam dolduran değere çarpan
  static const double startZoomFactor = 1.0;
  static const double maxZoomFactor = 2.6;
  static const double wheelZoomStep = 0.0015;
  static const double focusSeconds = 0.6;
  static const double nextFocusDelay = 0.9;

  // Yarım yapı: ilk adımdaki opaklık, adım arttıkça 1'e çıkar
  static const double partialMinOpacity = 0.45;
  static const double ruinUnderOpacity = 0.6;

  // Sıradaki yapının işaret halkası
  static const double markerWidth = 0.95;
  static const double markerHeight = 0.42;
  static const double markerOffsetY = 0.38;
  static const double markerStroke = 3;
  static const double markerPulseScale = 1.12;
  static const double markerPulseSeconds = 0.7;

  // Onarım efekti
  static const double popScale = 1.22;
  static const double popSeconds = 0.14;
  static const int dustCount = 18;
  static const double dustSpeed = 70;
  static const double dustRadius = 4;
  static const double dustLife = 0.6;
  static const int sparkleCount = 12;
  static const double sparkleSpeed = 120;
  static const double sparkleSize = 16;
  static const double sparkleLife = 0.9;
}
