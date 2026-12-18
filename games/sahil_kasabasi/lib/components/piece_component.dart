import 'dart:math';
import 'dart:ui';

import 'package:flame/components.dart';
import 'package:flame/effects.dart';
import 'package:flame/events.dart';
import 'package:flutter/painting.dart' show TextStyle, FontWeight;

import '../assets.dart';
import '../config/palette.dart';
import '../config/texts.dart';
import '../config/visual_config.dart';
import '../game/merge_game.dart';
import '../state/cell_value.dart';
import '../state/game_state.dart';
import 'board_component.dart';

/// Tahtadaki tek eşya ya da üretici. Sürüklenir, dokunulur.
class PieceComponent extends PositionComponent
    with DragCallbacks, TapCallbacks, HasGameReference<MergeGame> {
  PieceComponent({
    required this.cellIndex,
    required this.value,
    required this.board,
  }) : _generatorId = generatorOf(value)?.id,
       super(anchor: Anchor.center);

  final int cellIndex;
  final String value;
  final BoardComponent board;
  final String? _generatorId;

  late final Sprite _sprite;
  late final Sprite _check;
  double _dragDistance = 0;
  bool _effectBusy = false;
  final Map<double, TextPaint> _textPaints = {};

  static final _genBase = Paint();
  static final _dim = Paint()..color = Palette.generatorDim;
  static final _badge = Paint()..color = Palette.badge;
  static final _outlinePaint = Paint()
    ..colorFilter = const ColorFilter.mode(
      Palette.itemOutline,
      BlendMode.srcIn,
    );
  static final _shadowPaint = Paint()
    ..colorFilter = const ColorFilter.mode(Palette.itemShadow, BlendMode.srcIn);

  /// Kontur için 8 yön (birim uzunlukta).
  static final _outlineDirections = [
    for (var i = 0; i < 8; i++) Vector2(cos(i * pi / 4), sin(i * pi / 4)),
  ];

  bool get isGenerator => _generatorId != null;
  GameState get _state => board.state;

  @override
  Future<void> onLoad() async {
    _sprite = Sprite(game.images.fromCache(Assets.ofValue(value)));
    _check = Sprite(game.images.fromCache(Assets.check));
  }

  // ---------- Çizim ----------

  @override
  void render(Canvas canvas) {
    final s = size.x;
    final pad = s * VisualConfig.piecePadding;
    final box = s - 2 * pad;
    final center = Offset(s / 2, s / 2);

    if (isGenerator) {
      _genBase.shader = Gradient.linear(
        Offset(pad, pad),
        Offset(s - pad, s - pad),
        Palette.generatorBase,
        Palette.generatorBaseStops,
      );
      canvas.drawCircle(center, box / 2, _genBase);
    }

    _renderSprite(
      canvas,
      center,
      isGenerator ? box * VisualConfig.generatorIconScale : box,
    );

    if (isGenerator) {
      _renderGeneratorStatus(canvas, s, box, center);
    } else if (_state.isNeeded(value)) {
      final c = s * VisualConfig.checkSize;
      _check.render(
        canvas,
        position: Vector2(s - c - pad / 2, pad / 2),
        size: Vector2.all(c),
      );
    }
  }

  /// Görseli en-boy oranını koruyarak kutuya sığdırır. Önce gölge, sonra
  /// koyu kontur (silüet 8 yöne kaydırılır), en üstte görselin kendisi:
  /// açık renkli eşyalar da açık zeminde okunur.
  void _renderSprite(Canvas canvas, Offset center, double box) {
    final src = _sprite.srcSize;
    final k = min(box / src.x, box / src.y);
    final drawSize = Vector2(src.x * k, src.y * k);
    final origin = Vector2(
      center.dx - drawSize.x / 2,
      center.dy - drawSize.y / 2,
    );

    _sprite.render(
      canvas,
      position: origin + Vector2(0, size.x * VisualConfig.itemShadowOffset),
      size: drawSize,
      overridePaint: _shadowPaint,
    );
    final o = size.x * VisualConfig.itemOutlineWidth;
    for (final d in _outlineDirections) {
      _sprite.render(
        canvas,
        position: origin + d * o,
        size: drawSize,
        overridePaint: _outlinePaint,
      );
    }
    _sprite.render(canvas, position: origin, size: drawSize);
  }

  void _renderGeneratorStatus(
    Canvas canvas,
    double s,
    double box,
    Offset center,
  ) {
    final id = _generatorId!;
    final charges = _state.chargesOf(id);
    if (charges == 0) {
      canvas.drawCircle(center, box / 2, _dim);
      _paint(s * VisualConfig.cooldownFont).render(
        canvas,
        Texts.clock(_state.cooldownLeftSeconds(id)),
        Vector2(center.dx, center.dy),
        anchor: Anchor.center,
      );
      return;
    }
    final r = s * VisualConfig.badgeRadius;
    final at = Offset(
      s - r - VisualConfig.badgeInset,
      s - r - VisualConfig.badgeInset,
    );
    canvas.drawCircle(at, r, _badge);
    _paint(
      s * VisualConfig.badgeFont,
    ).render(canvas, '$charges', Vector2(at.dx, at.dy), anchor: Anchor.center);
  }

  TextPaint _paint(double fontSize) => _textPaints.putIfAbsent(
    fontSize,
    () => TextPaint(
      style: TextStyle(
        fontSize: fontSize,
        fontWeight: FontWeight.w800,
        color: Palette.badgeText,
      ),
    ),
  );

  // ---------- Girdi ----------

  @override
  void onTapUp(TapUpEvent event) {
    if (_dragDistance > VisualConfig.dragTapSlop) return;
    _state.tapCell(cellIndex);
  }

  @override
  void onDragStart(DragStartEvent event) {
    super.onDragStart(event);
    _dragDistance = 0;
    priority = VisualConfig.dragPriority;
  }

  @override
  void onDragUpdate(DragUpdateEvent event) {
    position += event.localDelta;
    _dragDistance += event.localDelta.length;
  }

  @override
  void onDragEnd(DragEndEvent event) {
    super.onDragEnd(event);
    priority = 0;
    final target = board.cellAt(position);
    if (target == null ||
        target == cellIndex ||
        _state.move(cellIndex, target) == MoveResult.none) {
      _returnHome();
    }
  }

  void _returnHome() => add(
    MoveEffect.to(
      board.cellCenter(cellIndex),
      EffectController(duration: VisualConfig.returnSeconds),
    ),
  );

  // ---------- Küçük efektler ----------

  void bump() => _once(
    ScaleEffect.to(
      Vector2.all(VisualConfig.bumpScale),
      EffectController(
        duration: VisualConfig.bumpSeconds,
        reverseDuration: VisualConfig.bumpSeconds,
      ),
    ),
  );

  void shake() => _once(
    MoveEffect.by(
      Vector2(size.x * VisualConfig.shakeOffset, 0),
      EffectController(
        duration: VisualConfig.shakeSeconds,
        reverseDuration: VisualConfig.shakeSeconds,
        repeatCount: VisualConfig.shakeRepeat,
      ),
    ),
  );

  void _once(Effect e) {
    if (_effectBusy) return;
    _effectBusy = true;
    e.onComplete = () => _effectBusy = false;
    add(e);
  }
}
