import 'package:flame/game.dart';
import 'package:flutter/material.dart';

import '../config/ui_config.dart';
import '../game/merge_game.dart';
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

  @override
  Widget build(BuildContext context) => ScreenFrame(
    child: Column(
      children: [
        Hud(state: widget.state),
        OrdersBar(state: widget.state),
        Expanded(
          child: Padding(
            padding: const EdgeInsets.all(UiConfig.boardPadding),
            child: GameWidget(game: _game),
          ),
        ),
        InfoBar(state: widget.state),
      ],
    ),
  );
}
