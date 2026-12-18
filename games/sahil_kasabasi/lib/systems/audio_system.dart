import 'dart:async';

import 'package:flame_audio/flame_audio.dart';

import '../assets.dart';
import '../state/game_event.dart';
import '../state/game_state.dart';

/// Oyun olaylarını dinler, ilgili sesi çalar.
class AudioSystem {
  AudioSystem(this.state);

  final GameState state;
  StreamSubscription<GameEvent>? _sub;

  Future<void> start() async {
    try {
      await FlameAudio.audioCache.loadAll(Assets.allSounds);
    } catch (_) {
      // Ses yüklenemezse oyun sessiz devam eder.
    }
    _sub = state.events.listen(_onEvent);
  }

  void stop() => _sub?.cancel();

  void _onEvent(GameEvent e) {
    final sound = switch (e) {
      GeneratorTapped() => Assets.sfxTap,
      ItemMoved() || ItemsSwapped() => Assets.sfxDrop,
      ItemsMerged() => Assets.sfxMerge,
      ItemSold() => Assets.sfxDrop,
      GeneratorEmpty() || BoardFull() => Assets.sfxError,
      OrderCompleted() => Assets.sfxOrder,
      BuildingRepaired() => Assets.sfxBuild,
      PlayerLeveledUp() => Assets.sfxLevelUp,
      ItemSpawned() => null,
    };
    if (sound == null) return;
    unawaited(FlameAudio.play(sound).then((_) {}, onError: (_) {}));
  }
}
