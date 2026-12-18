/// Ekranda görünen tüm metinler. Veri adları (eşya, yapı, müşteri)
/// levels/ altındadır.
class Texts {
  Texts._();

  static const appTitle = 'Sahil Kasabası';
  static const town = 'Kasaba';
  static const deliver = 'Teslim et';
  static const hintEmpty =
      'Aynı iki eşyayı üst üste sürükle, bir üst seviyeye birleşsin.';
  static const lockedBuilding = 'Önceki yapıyı bitir.';
  static const townDoneTitle = 'Kasaba yeniden ayağa kalktı!';
  static const townDoneBody =
      'Tüm yapılar onarıldı. Siparişlerle para toplamaya devam edebilirsin.';

  static String sell(int coins) => 'Sat +$coins';
  static String recharge(int coins) => 'Doldur $coins';
  static String repair(int stars) => 'Onar $stars';
  static String generatorReady(int charges, int max) =>
      'Dokun, eşya üretsin · $charges/$max';
  static String generatorResting(int seconds) =>
      'Dinleniyor · ${clock(seconds)}';
  static String itemLevel(String chain, int level, int max) =>
      '$chain · seviye $level/$max';
  static String itemMax(String chain) => '$chain · en yüksek seviye';

  /// 75 → "1:15"
  static String clock(int seconds) =>
      '${seconds ~/ 60}:${(seconds % 60).toString().padLeft(2, '0')}';
}
