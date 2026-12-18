import 'dart:math';

import 'package:flutter/material.dart';

import '../assets.dart';
import '../config/palette.dart';
import '../config/texts.dart';
import '../config/town_config.dart';
import '../config/ui_config.dart';
import '../levels/town.dart';
import '../state/game_state.dart';
import 'theme.dart';

/// Haritada yapıya dokununca açılan panel: durum, adım yıldızları, onar.
/// Onar'a basınca panel kapanır, efekt haritada görünsün diye.
Future<void> showBuildingSheet(
  BuildContext context,
  GameState state,
  BuildingDef building,
) => showModalBottomSheet<void>(
  context: context,
  backgroundColor: Palette.surface,
  showDragHandle: true,
  constraints: const BoxConstraints(maxWidth: UiConfig.maxContentWidth),
  shape: const RoundedRectangleBorder(
    borderRadius: BorderRadius.vertical(
      top: Radius.circular(UiConfig.sheetRadius),
    ),
  ),
  builder: (_) => _BuildingSheet(state: state, building: building),
);

class _BuildingSheet extends StatelessWidget {
  const _BuildingSheet({required this.state, required this.building});

  final GameState state;
  final BuildingDef building;

  @override
  Widget build(BuildContext context) {
    final steps = state.stepsOf(building);
    final total = building.stepCosts.length;
    return SafeArea(
      child: Padding(
        padding: const EdgeInsets.fromLTRB(20, 0, 20, 20),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Row(
              children: [
                _picture(context),
                const SizedBox(width: 14),
                Expanded(child: _details(steps, total)),
              ],
            ),
            const SizedBox(height: 16),
            _action(context, steps, total),
          ],
        ),
      ),
    );
  }

  /// Görsel kaynak pikselinden büyük çizilmez; yoğun ekranda küçülür ama
  /// bulanıklaşmaz.
  Widget _picture(BuildContext context) {
    final sharp =
        TownConfig.sourceTilePx / MediaQuery.devicePixelRatioOf(context);
    final side = min(UiConfig.buildingPicture, sharp);
    return SizedBox.square(
      dimension: UiConfig.buildingPicture,
      child: Center(
        child: Image.asset(
          Assets.flutter(building.sprite),
          width: side,
          height: side,
        ),
      ),
    );
  }

  Widget _details(int steps, int total) => Column(
    crossAxisAlignment: CrossAxisAlignment.start,
    children: [
      Text(
        building.name,
        style: const TextStyle(
          color: Palette.text,
          fontSize: UiConfig.cardTitleFont,
          fontWeight: FontWeight.w800,
        ),
      ),
      const SizedBox(height: 2),
      Text(
        building.description,
        style: const TextStyle(
          color: Palette.muted,
          fontSize: UiConfig.smallFont,
        ),
      ),
      const SizedBox(height: 8),
      Row(
        children: [
          for (var i = 0; i < total; i++)
            Padding(
              padding: const EdgeInsets.only(right: 4),
              child: AssetIcon(
                Assets.flutter(i < steps ? Assets.star : Assets.starOutline),
                size: UiConfig.stepStar,
              ),
            ),
          const SizedBox(width: 6),
          Text(
            Texts.repairProgress(steps, total),
            style: const TextStyle(
              color: Palette.muted,
              fontSize: UiConfig.smallFont,
            ),
          ),
        ],
      ),
    ],
  );

  Widget _action(BuildContext context, int steps, int total) {
    if (steps >= total) return _note(Texts.buildingDone);
    final current = state.currentBuilding;
    if (current?.id != building.id) {
      return _note(Texts.lockedBy(current?.name ?? ''));
    }
    final cost = building.stepCosts[steps];
    final missing = cost - state.stars;
    return Column(
      children: [
        SizedBox(
          width: double.infinity,
          child: AccentButton(
            label: Texts.repair(cost),
            icon: AssetIcon(
              Assets.flutter(Assets.star),
              size: UiConfig.buttonIcon,
            ),
            onPressed: missing > 0
                ? null
                : () {
                    Navigator.of(context).pop();
                    state.repair(building);
                  },
          ),
        ),
        if (missing > 0) ...[
          const SizedBox(height: 8),
          Text(
            Texts.needStars(missing),
            style: const TextStyle(
              color: Palette.muted,
              fontSize: UiConfig.smallFont,
            ),
          ),
        ],
      ],
    );
  }

  Widget _note(String text) => Container(
    width: double.infinity,
    padding: const EdgeInsets.all(12),
    decoration: BoxDecoration(
      color: Palette.accentSoft,
      borderRadius: BorderRadius.circular(UiConfig.panelRadius),
    ),
    child: Text(
      text,
      textAlign: TextAlign.center,
      style: const TextStyle(
        color: Palette.accent,
        fontSize: UiConfig.hintFont,
      ),
    ),
  );
}
