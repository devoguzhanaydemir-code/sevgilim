import 'dart:async';
import 'dart:math';
import 'dart:ui';

import 'package:flame/components.dart';
import 'package:flame/effects.dart';
import 'package:flutter/animation.dart';

import '../config/palette.dart';
import '../config/visual_config.dart';
import '../state/game_event.dart';
import '../state/game_state.dart';
import 'piece_component.dart';

/// Izgarayı çizer, durumdaki hücrelerle taşları eşler.
class BoardComponent extends PositionComponent {
  BoardComponent(this.state);

  final GameState state;
  final Map<int, PieceComponent> _pieces = {};
  final Map<int, int> _spawnFrom = {};
  final Set<int> _pop = {};
  StreamSubscription<GameEvent>? _sub;
  double cellSize = 0;

  static const _cols = GameState.cols;
  static const _rows = GameState.rows;
  final _cellPaint = Paint()..color = Palette.cell;
  final _cellPaintAlt = Paint()..color = Palette.cellAlt;
  final _selectPaint = Paint()
    ..style = PaintingStyle.stroke
    ..color = Palette.select;

  @override
  Future<void> onLoad() async {
    _sub = state.events.listen(_onEvent);
    state.addListener(_sync);
    _sync();
  }

  @override
  void onRemove() {
    _sub?.cancel();
    state.removeListener(_sync);
    super.onRemove();
  }

  @override
  void onGameResize(Vector2 size) {
    super.onGameResize(size);
    cellSize = min(size.x / _cols, size.y / _rows);
    this.size = Vector2(_cols * cellSize, _rows * cellSize);
    position = (size - this.size) / 2;
    _selectPaint.strokeWidth = max(
      VisualConfig.selectStrokeMin,
      cellSize * VisualConfig.selectStroke,
    );
    for (final p in _pieces.values) {
      p.size = Vector2.all(cellSize);
      p.position = cellCenter(p.cellIndex);
    }
  }

  Vector2 cellCenter(int i) =>
      Vector2((i % _cols + 0.5) * cellSize, (i ~/ _cols + 0.5) * cellSize);

  int? cellAt(Vector2 local) {
    if (cellSize == 0) return null;
    final c = (local.x / cellSize).floor();
    final r = (local.y / cellSize).floor();
    if (c < 0 || r < 0 || c >= _cols || r >= _rows) return null;
    return r * _cols + c;
  }

  @override
  void render(Canvas canvas) {
    final gap = cellSize * VisualConfig.cellGap;
    final radius = Radius.circular(cellSize * VisualConfig.cellRadius);
    for (var i = 0; i < _cols * _rows; i++) {
      final rect = RRect.fromRectAndRadius(
        Rect.fromLTWH(
          (i % _cols) * cellSize + gap,
          (i ~/ _cols) * cellSize + gap,
          cellSize - 2 * gap,
          cellSize - 2 * gap,
        ),
        radius,
      );
      final alt = (i % _cols + i ~/ _cols).isOdd;
      canvas.drawRRect(rect, alt ? _cellPaintAlt : _cellPaint);
      if (i == state.selectedCell) canvas.drawRRect(rect, _selectPaint);
    }
  }

  void _onEvent(GameEvent e) {
    switch (e) {
      case ItemSpawned(:final from, :final to):
        _spawnFrom[to] = from;
      case ItemsMerged(:final cell):
        _pop.add(cell);
      case GeneratorTapped(:final cell):
        _pieces[cell]?.bump();
      case GeneratorEmpty(:final cell):
        _pieces[cell]?.shake();
      default:
        break;
    }
  }

  /// Durumdaki hücreleri taşlarla eşitler; değişen hücrenin taşı yenilenir.
  void _sync() {
    for (var i = 0; i < state.cellCount; i++) {
      final value = state.cellAt(i);
      final piece = _pieces[i];
      if (piece != null && piece.value == value) continue;
      if (piece != null) {
        piece.removeFromParent();
        _pieces.remove(i);
      }
      if (value == null) continue;
      final p = PieceComponent(cellIndex: i, value: value, board: this)
        ..size = Vector2.all(cellSize)
        ..position = cellCenter(i);
      _animateArrival(p, i);
      _pieces[i] = p;
      add(p);
    }
    _spawnFrom.clear();
    _pop.clear();
  }

  void _animateArrival(PieceComponent p, int i) {
    final from = _spawnFrom[i];
    if (from != null) {
      p
        ..position = cellCenter(from)
        ..scale = Vector2.all(VisualConfig.spawnStartScale)
        ..add(
          MoveEffect.to(
            cellCenter(i),
            EffectController(
              duration: VisualConfig.spawnFlySeconds,
              curve: Curves.easeOutBack,
            ),
          ),
        )
        ..add(
          ScaleEffect.to(
            Vector2.all(1),
            EffectController(duration: VisualConfig.spawnFlySeconds),
          ),
        );
    }
    if (_pop.contains(i)) {
      p.add(
        ScaleEffect.to(
          Vector2.all(VisualConfig.mergePopScale),
          EffectController(
            duration: VisualConfig.popSeconds,
            reverseDuration: VisualConfig.popSeconds,
          ),
        ),
      );
    }
  }
}
