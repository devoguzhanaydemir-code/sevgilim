/// Oyun kuralları: tahta, üretici, ekonomi, sipariş, kayıt.
/// Görsel oranlar [VisualConfig], arayüz boyutları [UiConfig], renkler
/// [Palette], metinler [Texts] içindedir.
class GameConfig {
  GameConfig._();

  // Tahta
  static const int boardCols = 7;
  static const int boardRows = 9;

  // Üreticiler
  static const int generatorCharges = 8;
  static const int generatorCooldownSeconds = 45;
  static const int rechargeCoinCost = 20;

  // Ekonomi
  static const int startCoins = 0;
  static const int startStars = 0;
  static const int sellCoinPerLevel = 1;
  static const int orderCoinPerLevel = 4;

  // Siparişler
  static const int activeOrderCount = 3;
  static const int orderBaseMaxLevel = 2;

  /// Her N onarım adımında siparişin en yüksek seviyesi +1.
  static const int orderProgressPerLevel = 2;
  static const int orderSecondItemFromProgress = 2;

  /// Sipariş seviyesi, en yüksek seviyenin en fazla bu kadar altına iner.
  static const int orderLevelSpread = 2;
  static const int bigOrderLevelSum = 7;
  static const int bigOrderStars = 2;
  static const int smallOrderStars = 1;

  // Kayıt
  static const String saveKey = 'sahil_kasabasi_kayit';
  static const int saveVersion = 1;
  static const int saveDebounceMs = 400;
}
