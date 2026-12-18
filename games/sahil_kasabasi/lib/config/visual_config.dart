/// Flame tahtasındaki çizim oranları ve efekt süreleri.
/// Oranlar hücre boyuna göredir (0.1 = hücrenin %10'u).
class VisualConfig {
  VisualConfig._();

  // Hücre
  static const double cellRadius = 0.18;
  static const double cellGap = 0.04;
  static const double selectStroke = 0.05;
  static const double selectStrokeMin = 2;

  // Taş
  static const double piecePadding = 0.1;
  static const double generatorIconScale = 0.72;
  static const double checkSize = 0.3;
  static const double badgeRadius = 0.14;
  static const double badgeInset = 2;
  static const double badgeFont = 0.18;
  static const double cooldownFont = 0.22;
  static const double spawnStartScale = 0.4;

  // Eşya konturu ve gölgesi (açık zeminde okunurluk)
  static const double itemOutlineWidth = 0.022;
  static const double itemShadowOffset = 0.035;

  // Girdi
  static const double dragTapSlop = 6;
  static const int dragPriority = 100;

  // Efektler (saniye)
  static const double mergePopScale = 1.2;
  static const double popSeconds = 0.12;
  static const double spawnFlySeconds = 0.25;
  static const double returnSeconds = 0.15;
  static const double bumpScale = 0.9;
  static const double bumpSeconds = 0.06;
  static const double shakeOffset = 0.06;
  static const double shakeSeconds = 0.05;
  static const int shakeRepeat = 2;
}
