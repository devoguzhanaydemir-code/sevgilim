import '../state/cell_value.dart';

/// İki değer birleşebiliyorsa sonucu, değilse null döner.
String? mergeResult(String a, String b) {
  if (a != b) return null;
  final info = parseItem(a);
  if (info == null || info.isMax) return null;
  return itemValue(info.chain.id, info.level + 1);
}
