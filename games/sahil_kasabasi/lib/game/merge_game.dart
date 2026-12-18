import 'dart:ui';

import 'package:flame/game.dart';

import '../assets.dart';
import '../components/board_component.dart';
import '../config/palette.dart';
import '../state/game_state.dart';
import '../systems/audio_system.dart';

/// Ana oyun sınıfı: görselleri yükler, tahtayı ve sistemleri bağlar.
class MergeGame extends FlameGame {
  MergeGame(this.state);

  final GameState state;
  late final AudioSystem _audio;

  @override
  Color backgroundColor() => Palette.transparent;

  @override
  Future<void> onLoad() async {
    await images.loadAll(Assets.gameImages);
    _audio = AudioSystem(state);
    await _audio.start();
    add(BoardComponent(state));
  }

  @override
  void onRemove() {
    _audio.stop();
    super.onRemove();
  }
}
