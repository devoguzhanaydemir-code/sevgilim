import 'package:flame/game.dart';
import 'package:flutter/material.dart';

import '../assets.dart';
import '../config/palette.dart';
import '../config/texts.dart';
import '../config/ui_config.dart';
import '../game/town_game.dart';
import '../state/game_state.dart';
import 'building_sheet.dart';
import 'theme.dart';

/// Kasaba: Flame haritası, üstte başlık çubuğu. Yapıya dokununca panel.
class TownScreen extends StatefulWidget {
  const TownScreen({super.key, required this.state});

  final GameState state;

  @override
  State<TownScreen> createState() => _TownScreenState();
}

class _TownScreenState extends State<TownScreen> {
  late final TownGame _game = TownGame(
    state: widget.state,
    onBuildingTap: (b) => showBuildingSheet(context, widget.state, b),
    devicePixelRatio: 1,
  );

  @override
  Widget build(BuildContext context) {
    // Oyun yüklenmeden önce de, ekran değişince de güncel yoğunluk geçer.
    _game.devicePixelRatio = MediaQuery.devicePixelRatioOf(context);
    return _scaffold(context);
  }

  Widget _scaffold(BuildContext context) => Scaffold(
    backgroundColor: Palette.townSea,
    body: Stack(
      children: [
        Positioned.fill(child: GameWidget(game: _game)),
        SafeArea(
          child: Padding(
            padding: const EdgeInsets.all(UiConfig.townBarPadding),
            child: ListenableBuilder(
              listenable: widget.state,
              builder: (context, _) => Column(
                children: [
                  _bar(context),
                  if (widget.state.townCompleted) ...[
                    const SizedBox(height: 8),
                    const _CompletedBanner(),
                  ],
                ],
              ),
            ),
          ),
        ),
      ],
    ),
  );

  Widget _bar(BuildContext context) => Container(
    padding: const EdgeInsets.fromLTRB(4, 4, 10, 4),
    decoration: BoxDecoration(
      color: Palette.surface,
      borderRadius: BorderRadius.circular(UiConfig.townBarRadius),
      border: Border.all(color: Palette.border),
      boxShadow: const [
        BoxShadow(
          color: Palette.shadow,
          blurRadius: UiConfig.panelShadowBlur,
          offset: Offset(0, UiConfig.panelShadowY),
        ),
      ],
    ),
    child: Row(
      children: [
        IconButton(
          onPressed: () => Navigator.of(context).pop(),
          icon: const Icon(Icons.arrow_back, color: Palette.text),
        ),
        const Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            mainAxisSize: MainAxisSize.min,
            children: [
              TitleText(Texts.town, size: UiConfig.titleFont),
              Text(
                Texts.townHint,
                style: TextStyle(
                  color: Palette.muted,
                  fontSize: UiConfig.tinyFont,
                ),
              ),
            ],
          ),
        ),
        CounterChip(
          icon: Assets.flutter(Assets.star),
          value: widget.state.stars,
        ),
      ],
    ),
  );
}

class _CompletedBanner extends StatelessWidget {
  const _CompletedBanner();

  @override
  Widget build(BuildContext context) => const SurfacePanel(
    highlight: true,
    padding: EdgeInsets.all(14),
    child: Column(
      children: [
        TitleText(Texts.townDoneTitle, size: UiConfig.bannerFont),
        SizedBox(height: 4),
        Text(
          Texts.townDoneBody,
          textAlign: TextAlign.center,
          style: TextStyle(color: Palette.muted, fontSize: UiConfig.hintFont),
        ),
      ],
    ),
  );
}
