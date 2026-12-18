import 'dart:math';
import 'dart:ui';

import 'package:flame/components.dart';
import 'package:flame/effects.dart';
import 'package:flame/events.dart';
import 'package:flame/particles.dart';

import '../assets.dart';
import '../config/palette.dart';
import '../config/town_config.dart';
import '../levels/town.dart';
import 'native_sprite.dart';
import '../state/game_state.dart';

/// Haritadaki yapı: başlanmadıysa yıkıntı, yarımsa soluk, bitince tam renk.
/// Dokununca [onTap] çağrılır; panel açmak UI'ın işidir.
class BuildingComponent extends PositionComponent with TapCallbacks {
  BuildingComponent({
    required this.def,
    required this.state,
    required this.onTap,
    required Vector2 center,
  }) : super(
         position: center,
         size: Vector2.all(TownConfig.tileSize),
         anchor: Anchor.center,
       );

  final BuildingDef def;
  final GameState state;
  final void Function(BuildingDef) onTap;

  late final Sprite _building;
  late final Sprite _ruin;
  late final Sprite _star;
  final _rng = Random();

  static final _ruinUnder = Paint()
    ..color = Color.fromRGBO(0, 0, 0, TownConfig.ruinUnderOpacity);
  static final _dust = Paint()..color = Palette.townDust;

  @override
  Future<void> onLoad() async {
    final images = findGame()!.images;
    final image = images.fromCache(def.sprite);
    _building = Sprite(image);
    size = nativeSize(image);
    _ruin = Sprite(images.fromCache(Assets.townRuin));
    _star = Sprite(images.fromCache(Assets.star));
  }

  @override
  void render(Canvas canvas) {
    final steps = state.stepsOf(def);
    final total = def.stepCosts.length;
    if (steps == 0) {
      _ruin.render(canvas, size: size);
    } else if (steps >= total) {
      _building.render(canvas, size: size);
    } else {
      _ruin.render(canvas, size: size, overridePaint: _ruinUnder);
      _building.render(canvas, size: size, overridePaint: _partialPaint(steps));
    }
  }

  /// Adım arttıkça yapı belirginleşir: ilk adımda en soluk, sona doğru tam.
  Paint _partialPaint(int steps) {
    const min = TownConfig.partialMinOpacity;
    final t = steps / def.stepCosts.length;
    return Paint()
      ..color = Color.fromRGBO(0, 0, 0, min + (1 - min) * t)
      ..colorFilter = const ColorFilter.matrix(Palette.halfGreyMatrix);
  }

  @override
  void onTapUp(TapUpEvent event) => onTap(def);

  /// Onarım efekti: sıçrama + toz; bittiyse yıldız saçılır.
  void playRepair({required bool completed}) {
    add(
      ScaleEffect.to(
        Vector2.all(TownConfig.popScale),
        EffectController(duration: TownConfig.popSeconds, alternate: true),
      ),
    );
    parent?.add(_burst(TownConfig.dustCount, TownConfig.dustSpeed, _dustDot));
    if (completed) {
      parent?.add(
        _burst(TownConfig.sparkleCount, TownConfig.sparkleSpeed, _sparkle),
      );
    }
  }

  ParticleSystemComponent _burst(
    int count,
    double speed,
    Particle Function() child,
  ) => ParticleSystemComponent(
    position: position.clone(),
    priority: priority + 1,
    particle: Particle.generate(
      count: count,
      lifespan: TownConfig.dustLife,
      generator: (_) {
        final angle = _rng.nextDouble() * 2 * pi;
        final v =
            Vector2(cos(angle), sin(angle)) *
            (speed * (0.5 + _rng.nextDouble()));
        return AcceleratedParticle(speed: v, acceleration: -v, child: child());
      },
    ),
  );

  Particle _dustDot() =>
      CircleParticle(radius: TownConfig.dustRadius, paint: _dust);

  Particle _sparkle() => SpriteParticle(
    sprite: _star,
    size: Vector2.all(TownConfig.sparkleSize),
    lifespan: TownConfig.sparkleLife,
  );
}
