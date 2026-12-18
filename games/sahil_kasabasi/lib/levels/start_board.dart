/// Yeni oyunda tahtanın başlangıç dizilimi.
/// Koordinatlar tahta boyutunun içinde olmalı (test kontrol eder).
class StartPiece {
  const StartPiece.generator(this.col, this.row, String id)
    : generatorId = id,
      chainId = null,
      level = 0;

  const StartPiece.item(this.col, this.row, String chain, this.level)
    : chainId = chain,
      generatorId = null;

  final int col;
  final int row;
  final String? generatorId;
  final String? chainId;
  final int level;
}

const startBoard = <StartPiece>[
  StartPiece.generator(1, 4, 'boat'),
  StartPiece.generator(5, 4, 'toolbox'),
  StartPiece.item(2, 3, 'fish', 1),
  StartPiece.item(2, 5, 'fish', 1),
  StartPiece.item(4, 3, 'tool', 1),
  StartPiece.item(4, 5, 'tool', 1),
];

const customerNames = <String>[
  'Deniz',
  'Ada',
  'Mert',
  'Ece',
  'Kaan',
  'Lale',
  'Umut',
  'Nehir',
  'Rüzgar',
  'Su',
];
