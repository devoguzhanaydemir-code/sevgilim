import '../levels/items.dart';

/// Tahta hücresindeki değerin tek tanımı.
/// Eşya: `<zincir>_<seviye>` (ör. `fish_3`), üretici: `gen:<kimlik>`.
/// Bu biçimi yalnızca bu dosya bilir; başka yerde string birleştirilmez.
const _generatorPrefix = 'gen:';

String generatorValue(String generatorId) => '$_generatorPrefix$generatorId';

String itemValue(String chainId, int level) => '${chainId}_$level';

bool isGeneratorValue(String value) => value.startsWith(_generatorPrefix);

GeneratorDef? generatorOf(String value) => isGeneratorValue(value)
    ? generatorById(value.substring(_generatorPrefix.length))
    : null;

class ItemInfo {
  const ItemInfo(this.chain, this.level);

  final ItemChain chain;
  final int level;

  String get name => chain.levelNames[level - 1];
  bool get isMax => level >= chain.maxLevel;
}

ItemInfo? parseItem(String value) {
  if (isGeneratorValue(value)) return null;
  final i = value.lastIndexOf('_');
  if (i <= 0) return null;
  final level = int.tryParse(value.substring(i + 1));
  final chain = chainById(value.substring(0, i));
  if (level == null || chain == null) return null;
  if (level < 1 || level > chain.maxLevel) return null;
  return ItemInfo(chain, level);
}

/// Tanınan bir eşya ya da üretici mi? Eski/bozuk kayıtları ayıklamak için.
bool isValidValue(String value) =>
    parseItem(value) != null || generatorOf(value) != null;
