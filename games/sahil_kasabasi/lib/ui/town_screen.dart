import 'package:flutter/material.dart';

import '../assets.dart';
import '../config/palette.dart';
import '../config/texts.dart';
import '../config/ui_config.dart';
import '../levels/town.dart';
import '../state/game_state.dart';
import 'theme.dart';

/// Kasaba: yıldızlarla yapıları sırayla onar.
class TownScreen extends StatelessWidget {
  const TownScreen({super.key, required this.state});

  final GameState state;

  @override
  Widget build(BuildContext context) => ScreenFrame(
    child: ListenableBuilder(
      listenable: state,
      builder: (context, _) => Column(
        children: [
          _header(context),
          Expanded(
            child: ListView(
              padding: const EdgeInsets.fromLTRB(14, 4, 14, 20),
              children: [
                if (state.townCompleted) const _CompletedBanner(),
                for (final b in buildings)
                  Padding(
                    padding: const EdgeInsets.only(bottom: 10),
                    child: _BuildingCard(state: state, building: b),
                  ),
              ],
            ),
          ),
        ],
      ),
    ),
  );

  Widget _header(BuildContext context) => Padding(
    padding: const EdgeInsets.fromLTRB(6, 8, 14, 10),
    child: Row(
      children: [
        IconButton(
          onPressed: () => Navigator.of(context).pop(),
          icon: const Icon(Icons.arrow_back, color: Palette.text),
        ),
        const Expanded(
          child: TitleText(Texts.town, size: UiConfig.screenTitleFont),
        ),
        CounterChip(icon: Assets.flutter(Assets.star), value: state.stars),
      ],
    ),
  );
}

class _CompletedBanner extends StatelessWidget {
  const _CompletedBanner();

  @override
  Widget build(BuildContext context) => const Padding(
    padding: EdgeInsets.only(bottom: 12),
    child: SurfacePanel(
      highlight: true,
      padding: EdgeInsets.all(16),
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
    ),
  );
}

class _BuildingCard extends StatelessWidget {
  const _BuildingCard({required this.state, required this.building});

  final GameState state;
  final BuildingDef building;

  @override
  Widget build(BuildContext context) {
    final steps = state.stepsOf(building);
    final done = state.isComplete(building);
    final current = state.currentBuilding?.id == building.id;
    final locked = !done && !current;

    return Opacity(
      opacity: locked ? 0.45 : 1,
      child: SurfacePanel(
        highlight: current,
        padding: const EdgeInsets.all(12),
        child: Row(
          children: [
            _BuildingPicture(building: building, done: done, steps: steps),
            const SizedBox(width: 14),
            Expanded(child: _details(steps, done, locked)),
            if (current) _repairButton(steps) else if (done) _doneIcon,
          ],
        ),
      ),
    );
  }

  Widget _details(int steps, bool done, bool locked) => Column(
    crossAxisAlignment: CrossAxisAlignment.start,
    children: [
      done
          ? TitleText(building.name, size: UiConfig.cardTitleFont)
          : Text(
              building.name,
              style: const TextStyle(
                color: Palette.text,
                fontWeight: FontWeight.w800,
                fontSize: UiConfig.cardTitleFont,
              ),
            ),
      const SizedBox(height: 2),
      Text(
        locked ? Texts.lockedBuilding : building.description,
        style: const TextStyle(
          color: Palette.muted,
          fontSize: UiConfig.smallFont,
        ),
      ),
      const SizedBox(height: 8),
      Row(
        children: [
          for (var i = 0; i < building.stepCosts.length; i++)
            Padding(
              padding: const EdgeInsets.only(right: 4),
              child: AssetIcon(
                Assets.flutter(i < steps ? Assets.star : Assets.starOutline),
                size: UiConfig.stepStar,
              ),
            ),
        ],
      ),
    ],
  );

  Widget _repairButton(int steps) {
    final cost = building.stepCosts[steps];
    return AccentButton(
      label: Texts.repair(cost),
      compact: true,
      icon: AssetIcon(Assets.flutter(Assets.star), size: UiConfig.buttonIcon),
      onPressed: state.stars >= cost ? () => state.repair(building) : null,
    );
  }

  static const _doneIcon = Icon(Icons.check_circle, color: Palette.accent);
}

/// Su zemininde yapı görseli: başlanmadıysa yıkıntı, yarımsa soluk.
class _BuildingPicture extends StatelessWidget {
  const _BuildingPicture({
    required this.building,
    required this.done,
    required this.steps,
  });

  final BuildingDef building;
  final bool done;
  final int steps;

  @override
  Widget build(BuildContext context) {
    final Widget picture;
    if (steps == 0) {
      picture = Image.asset(Assets.flutter(Assets.townRuin));
    } else if (done) {
      picture = Image.asset(Assets.flutter(building.sprite));
    } else {
      picture = ColorFiltered(
        colorFilter: const ColorFilter.matrix(Palette.halfGreyMatrix),
        child: Image.asset(Assets.flutter(building.sprite)),
      );
    }
    return ClipRRect(
      borderRadius: BorderRadius.circular(UiConfig.panelRadius),
      child: Container(
        width: UiConfig.buildingPicture,
        height: UiConfig.buildingPicture,
        padding: const EdgeInsets.all(8),
        decoration: BoxDecoration(
          image: DecorationImage(
            image: AssetImage(Assets.flutter(Assets.townWater)),
            repeat: ImageRepeat.repeat,
            scale: UiConfig.waterTileScale,
          ),
        ),
        child: picture,
      ),
    );
  }
}
