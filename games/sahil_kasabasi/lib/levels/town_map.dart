import 'dart:ui';

import '../assets.dart';
import '../config/palette.dart';

/// Kasaba haritası veri olarak: zemin ızgarası, süs ızgarası, serbest süsler
/// ve yapı yerleri. Haritayı değiştirmek = bu dosyayı değiştirmek.
class TownMapDef {
  const TownMapDef({
    required this.ground,
    required this.groundLegend,
    required this.landColor,
    required this.base,
    required this.decor,
    required this.decorDensity,
    required this.decorLegend,
    required this.extras,
    required this.spots,
  });

  /// Her karakter bir zemin karosu; tüm satırlar aynı uzunlukta.
  final List<String> ground;

  /// Karakter → karo görseli. null: düz kara rengi; karo olmadığı için
  /// dikiş çizgisi de olmaz.
  final Map<String, String?> groundLegend;
  final Color landColor;

  /// Her karonun altına çizilen taban (saydam kenarlı karolar için).
  final String base;

  /// Süs ızgarası: karo başına [decorDensity] × [decorDensity] hücre;
  /// '.' boş, diğer karakter hücre ortasına süs.
  final List<String> decor;
  final int decorDensity;
  final Map<String, String> decorLegend;

  /// Izgaraya oturmayan süsler (tekne gibi).
  final List<TownDecor> extras;

  /// Yapı kimliği → karo koordinatı.
  final Map<String, TownSpot> spots;

  int get cols => ground.first.length;
  int get rowCount => ground.length;
}

class TownSpot {
  const TownSpot(this.col, this.row);

  final double col;
  final double row;
}

class TownDecor {
  const TownDecor(this.sprite, this.col, this.row);

  final String sprite;
  final double col;
  final double row;
}

/// Süs ızgarasında boş hücre.
const townEmpty = '.';

const townMap = TownMapDef(
  ground: [
    'GGGGGGGGGG',
    'GGGGGGGGGG',
    'GGGGGGGGGG',
    'GGGGGGGGGG',
    'GGGGGGGGGG',
    'GGGGGGGGGG',
    'GGGGGGGGGG',
    'GGGGGGGGGG',
    'GGGGGGGGGG',
    'GGGGGGGGGG',
    'BBBBBBBBBB',
    'WWWWWWWWWW',
    'WWWWWWWWWW',
    'WWWWWWWWWW',
  ],
  groundLegend: {'G': null, 'B': Assets.townBeach, 'W': Assets.townWater},
  landColor: Palette.townLand,
  base: Assets.townWater,
  decorDensity: 2,
  decor: [
    'PTPTPPTPTPPTPTPPTPTP',
    'TPPTPTPPTPTPTPPTPTPT',
    'PTPP.TP.PT.TPP.TPTPP',
    'TP..........b....PTP',
    'PT..b.............TP',
    'T..........b......PT',
    'P.................TP',
    'TP..b............b.T',
    'P...........b.....T.',
    'TP................PT',
    'P...b.............TP',
    'T........b........PT',
    'P.........b.......TP',
    'T.................PT',
    'P..b.......b.....b.T',
    'T.................b.',
    'p.................qp',
    'q.......b........p..',
    'p.q.......p.....q..p',
    '..p..q.....p..q.....',
    '....................',
    '....................',
    '....................',
    '....................',
    '....................',
    '....................',
    '....................',
    '....................',
  ],
  decorLegend: {
    'T': Assets.townTree,
    'P': Assets.townPine,
    'b': Assets.townBush,
    'p': Assets.townPalm,
    'q': Assets.townPalmSmall,
  },
  extras: [TownDecor(Assets.townShip, 8, 12.2)],
  spots: {
    'pier': TownSpot(4, 11),
    'cafe': TownSpot(2, 8),
    'harbor': TownSpot(6, 6),
    'garden': TownSpot(3, 4),
    'lighthouse': TownSpot(7, 2),
  },
);
