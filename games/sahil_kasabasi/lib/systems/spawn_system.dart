import 'dart:math';

/// [origin] hücresine en yakın boş hücre; tahta doluysa null.
int? nearestEmptyCell(List<String?> cells, int origin, int cols) {
  final ox = origin % cols;
  final oy = origin ~/ cols;
  int? best;
  var bestDist = 1 << 30;
  for (var i = 0; i < cells.length; i++) {
    if (cells[i] != null) continue;
    final dx = i % cols - ox;
    final dy = i ~/ cols - oy;
    final d = dx * dx + dy * dy;
    if (d < bestDist) {
      bestDist = d;
      best = i;
    }
  }
  return best;
}

/// Ağırlıklara göre 1 tabanlı seviye seçer.
int rollLevel(List<int> weights, Random rng) {
  final total = weights.fold<int>(0, (a, b) => a + b);
  var r = rng.nextInt(total);
  for (var i = 0; i < weights.length; i++) {
    r -= weights[i];
    if (r < 0) return i + 1;
  }
  return 1;
}
