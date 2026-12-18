import 'package:flutter/material.dart';

import '../assets.dart';
import '../config/palette.dart';
import '../config/texts.dart';
import '../config/ui_config.dart';
import '../state/game_state.dart';
import 'theme.dart';
import 'town_screen.dart';

/// Üst çubuk: oyuncu seviyesi + XP, para, yıldız, kasaba butonu.
class Hud extends StatelessWidget {
  const Hud({super.key, required this.state});

  final GameState state;

  @override
  Widget build(BuildContext context) => ListenableBuilder(
    listenable: state,
    builder: (context, _) => Padding(
      padding: const EdgeInsets.fromLTRB(14, 10, 14, 8),
      child: Row(
        children: [
          Expanded(child: _LevelMeter(state: state)),
          CounterChip(icon: Assets.flutter(Assets.coin), value: state.coins),
          const SizedBox(width: 8),
          CounterChip(icon: Assets.flutter(Assets.star), value: state.stars),
          const SizedBox(width: 8),
          AccentButton(
            label: Texts.town,
            compact: true,
            onPressed: () => Navigator.of(context).push(
              MaterialPageRoute<void>(builder: (_) => TownScreen(state: state)),
            ),
          ),
        ],
      ),
    ),
  );
}

/// Seviye rozeti + ilerleme çubuğu.
class _LevelMeter extends StatelessWidget {
  const _LevelMeter({required this.state});

  final GameState state;

  @override
  Widget build(BuildContext context) => Row(
    children: [
      Container(
        width: UiConfig.levelBadge,
        height: UiConfig.levelBadge,
        alignment: Alignment.center,
        decoration: const BoxDecoration(
          gradient: Palette.accentGradient,
          shape: BoxShape.circle,
        ),
        child: Text(
          '${state.playerLevel}',
          style: const TextStyle(
            color: Palette.onAccent,
            fontWeight: FontWeight.w800,
            fontSize: UiConfig.buttonFont,
          ),
        ),
      ),
      const SizedBox(width: 8),
      Flexible(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          mainAxisSize: MainAxisSize.min,
          children: [
            Text(
              Texts.xpProgress(state.xp, state.xpToNext),
              style: const TextStyle(
                color: Palette.muted,
                fontSize: UiConfig.tinyFont,
                fontWeight: FontWeight.w600,
              ),
            ),
            const SizedBox(height: 3),
            SizedBox(
              width: UiConfig.levelBarWidth,
              child: ClipRRect(
                borderRadius: BorderRadius.circular(UiConfig.levelBarHeight),
                child: LinearProgressIndicator(
                  value: state.xp / state.xpToNext,
                  minHeight: UiConfig.levelBarHeight,
                  backgroundColor: Palette.surfaceAlt,
                  color: Palette.accent,
                ),
              ),
            ),
          ],
        ),
      ),
    ],
  );
}
