/// Kasaba ekranı: harita ölçüsü, kamera ve onarım efektleri.
/// Oranlar karo boyuna göredir.
class TownConfig {
  TownConfig._();

  /// Kaynak karonun piksel boyu. Her görsel bu ölçekte (1 kaynak piksel =
  /// tileSize / sourceTilePx dünya birimi) çizilir, hiç büyütülmez.
  static const double sourceTilePx = 256;

  /// Bir karonun dünya birimindeki boyu.
  static const double tileSize = 64;

  /// Bir kaynak pikselin dünya birimindeki karşılığı.
  static const double worldPerPx = tileSize / sourceTilePx;

  /// Bu yoğunlukta bulanıklık olmadan çıkılabilecek en yakın zoom.
  static double sharpZoomLimit(double devicePixelRatio) =>
      1 / (worldPerPx * devicePixelRatio);

  /// Karolar arasında ince çizgi kalmasın diye her karo bu kadar taşar.
  static const double tileOverlap = 1;

  // Kamera. En yakın zoom, ekran pikseli kaynak pikselini aşmayacak
  // şekilde cihazın piksel yoğunluğundan hesaplanır (bulanıklık olmaz).
  static const double startZoomFactor = 1.15;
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
