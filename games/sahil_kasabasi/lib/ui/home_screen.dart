import 'dart:async';

import 'package:flame/game.dart';
import 'package:flutter/material.dart';

import '../assets.dart';
import '../config/palette.dart';
import '../config/texts.dart';
import '../config/ui_config.dart';
import '../game/merge_game.dart';
import '../state/game_event.dart';
import '../state/game_state.dart';
import 'hud.dart';
import 'info_bar.dart';
import 'orders_bar.dart';
import 'theme.dart';

/// Ana ekran: üst çubuk, siparişler, tahta (Flame), bilgi çubuğu.
class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key, required this.state});

  final GameState state;

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  late final MergeGame _game = MergeGame(widget.state);
  StreamSubscription<GameEvent>? _sub;

  @override
  void initState() {
    super.initState();
    _sub = widget.state.events.listen((e) {
      if (e is PlayerLeveledUp && mounted) _showLevelUp(e);
    });
  }

  @override
  void dispose() {
    _sub?.cancel();
    super.dispose();
  }

  void _showLevelUp(PlayerLeveledUp e) => showDialog<void>(
    context: context,
    builder: (context) => AlertDialog(
      backgroundColor: Palette.surface,
      title: TitleText(Texts.levelUpTitle(e.level), accent: true),
      content: Row(
        children: [
          AssetIcon(Assets.flutter(Assets.star), size: UiConfig.infoIcon),
          const SizedBox(width: 12),
          Expanded(
            child: Text(
              Texts.levelUpBody(e.rewardCoins, e.rewardStars),
              style: const TextStyle(
                color: Palette.text,
                fontSize: UiConfig.bodyFont,
              ),
            ),
          ),
        ],
      ),
      actions: [
        AccentButton(
          label: Texts.close,
          onPressed: () => Navigator.of(context).pop(),
        ),
      ],
    ),
  );

  @override
  Widget build(BuildContext context) => ScreenFrame(
    child: Column(
      children: [
        Hud(state: widget.state),
        OrdersBar(state: widget.state),
        Expanded(
          child: Padding(
            padding: const EdgeInsets.all(UiConfig.boardPadding),
            child: Container(
              padding: const EdgeInsets.all(UiConfig.boardPadding),
              decoration: BoxDecoration(
                color: Palette.boardBg,
                borderRadius: BorderRadius.circular(UiConfig.panelRadius),
                boxShadow: const [
                  BoxShadow(
                    color: Palette.shadow,
                    blurRadius: UiConfig.panelShadowBlur,
                    offset: Offset(0, UiConfig.panelShadowY),
                  ),
                ],
              ),
              child: GameWidget(game: _game),
            ),
          ),
        ),
        InfoBar(state: widget.state),
      ],
    ),
  );
}
