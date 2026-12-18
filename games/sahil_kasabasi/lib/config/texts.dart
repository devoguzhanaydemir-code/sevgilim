/// Ekranda görünen tüm metinler. Veri adları (eşya, yapı, müşteri)
/// levels/ altındadır.
class Texts {
  Texts._();

  static const appTitle = 'Sahil Kasabası';
  static const town = 'Kasaba';
  static const deliver = 'Teslim et';
  static const hintEmpty =
      'Aynı iki eşyayı üst üste sürükle, bir üst seviyeye birleşsin.';
  static const townHint = 'Sürükle, iki parmakla yakınlaştır';
  static const buildingDone = 'Tamamlandı';
  static String lockedBy(String name) => 'Önce $name onarılmalı.';
  static String needStars(int missing) => '$missing yıldız daha lazım';
  static String repairProgress(int done, int total) => 'Onarım $done/$total';
  static const townDoneTitle = 'Kasaba yeniden ayağa kalktı!';
  static const townDoneBody =
      'Tüm yapılar onarıldı. Siparişlerle para toplamaya devam edebilirsin.';

  static const chainTarget = 'İstenen';
  static const chainOnBoard = 'tahtada';
  static const close = 'Tamam';
  static const chainNoSource = 'Bu zinciri üreten yapı henüz açılmadı.';

  /// Kısa seviye etiketi: oyuncu ve eşya seviyesi için.
  static String levelShort(int level) => 'Sv $level';
  static String xpProgress(int xp, int max) => '$xp/$max XP';
  static String levelUpTitle(int level) => 'Seviye $level!';
  static String levelUpBody(int coins, int stars) =>
      'Ödül: $coins para, $stars yıldız. Siparişler biraz zorlaştı.';
  static String chainTitle(String chain) => '$chain zinciri';
  static String chainSource(String generator) => 'Üretici: $generator';
  static String chainRecipe(String from, String to) => '2 × $from = 1 $to';
  static String chainStart(String name) => '$name üreticiden doğrudan çıkar.';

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
