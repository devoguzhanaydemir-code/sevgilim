import 'package:flutter/material.dart';

import '../assets.dart';
import '../config/texts.dart';
import '../state/game_state.dart';
import 'theme.dart';
import 'town_screen.dart';

/// Üst çubuk: oyun adı, para, yıldız, kasaba butonu.
class Hud extends StatelessWidget {
  const Hud({super.key, required this.state});

  final GameState state;

  @override
  Widget build(BuildContext context) => ListenableBuilder(
    listenable: state,
    builder: (context, _) => Padding(
      padding: const EdgeInsets.fromLTRB(14, 10, 14, 6),
      child: Row(
        children: [
          const Expanded(child: MetalText(Texts.appTitle)),
          CounterChip(icon: Assets.flutter(Assets.coin), value: state.coins),
          const SizedBox(width: 8),
          CounterChip(icon: Assets.flutter(Assets.star), value: state.stars),
          const SizedBox(width: 10),
          MetalButton(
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
