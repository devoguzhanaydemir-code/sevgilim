import 'package:flutter/material.dart';

import '../assets.dart';
import '../config/palette.dart';
import '../config/texts.dart';
import '../config/ui_config.dart';
import '../levels/items.dart';
import '../state/cell_value.dart';
import '../state/game_state.dart';
import 'theme.dart';

/// Siparişteki eşyaya dokununca açılır: zincirin tüm seviyeleri,
/// istenen seviye vurgulu, tahtadaki adetler ve tarif.
Future<void> showChainSheet(
  BuildContext context, {
  required GameState state,
  required String targetValue,
}) {
  final info = parseItem(targetValue);
  if (info == null) return Future.value();
  return showModalBottomSheet<void>(
    context: context,
    backgroundColor: Palette.surface,
    showDragHandle: true,
    constraints: const BoxConstraints(maxWidth: UiConfig.maxContentWidth),
    shape: const RoundedRectangleBorder(
      borderRadius: BorderRadius.vertical(
        top: Radius.circular(UiConfig.sheetRadius),
      ),
    ),
    builder: (_) => _ChainSheet(state: state, target: info),
  );
}

class _ChainSheet extends StatelessWidget {
  const _ChainSheet({required this.state, required this.target});

  final GameState state;
  final ItemInfo target;

  @override
  Widget build(BuildContext context) {
    final chain = target.chain;
    final generator = generatorDefs
        .where((g) => g.chainId == chain.id)
        .firstOrNull;
    final sourceOnBoard =
        generator != null && state.cells.contains(generatorValue(generator.id));

    return SafeArea(
      child: Padding(
        padding: const EdgeInsets.fromLTRB(20, 0, 20, 20),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              Texts.chainTitle(chain.name),
              style: const TextStyle(
                color: Palette.text,
                fontSize: UiConfig.cardTitleFont,
                fontWeight: FontWeight.w800,
              ),
            ),
            const SizedBox(height: 2),
            Text(
              sourceOnBoard
                  ? Texts.chainSource(generator.name)
                  : Texts.chainNoSource,
              style: const TextStyle(
                color: Palette.muted,
                fontSize: UiConfig.smallFont,
              ),
            ),
            const SizedBox(height: 16),
            Wrap(
              crossAxisAlignment: WrapCrossAlignment.center,
              spacing: 4,
              runSpacing: 10,
              children: [
                for (var l = 1; l <= chain.maxLevel; l++) ...[
                  _Step(
                    value: itemValue(chain.id, l),
                    level: l,
                    name: chain.levelNames[l - 1],
                    isTarget: l == target.level,
                    onBoard: state.cells
                        .where((c) => c == itemValue(chain.id, l))
                        .length,
                  ),
                  if (l < chain.maxLevel)
                    const Icon(
                      Icons.chevron_right,
                      size: UiConfig.chainArrow,
                      color: Palette.muted,
                    ),
                ],
              ],
            ),
            const SizedBox(height: 16),
            _recipe(chain),
          ],
        ),
      ),
    );
  }

  Widget _recipe(ItemChain chain) {
    final text = target.level == 1
        ? Texts.chainStart(target.name)
        : Texts.chainRecipe(chain.levelNames[target.level - 2], target.name);
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: Palette.accentSoft,
        borderRadius: BorderRadius.circular(UiConfig.panelRadius),
      ),
      child: Text(
        text,
        style: const TextStyle(
          color: Palette.text,
          fontSize: UiConfig.hintFont,
          fontWeight: FontWeight.w600,
        ),
      ),
    );
  }
}

class _Step extends StatelessWidget {
  const _Step({
    required this.value,
    required this.level,
    required this.name,
    required this.isTarget,
    required this.onBoard,
  });

  final String value;
  final int level;
  final String name;
  final bool isTarget;
  final int onBoard;

  @override
  Widget build(BuildContext context) => Container(
    width: UiConfig.chainStepWidth,
    padding: const EdgeInsets.symmetric(vertical: 8, horizontal: 4),
    decoration: BoxDecoration(
      color: isTarget ? Palette.accentSoft : Palette.surfaceAlt,
      borderRadius: BorderRadius.circular(UiConfig.panelRadius),
      border: Border.all(
        color: isTarget ? Palette.borderActive : Palette.border,
        width: isTarget ? 2 : 1,
      ),
    ),
    child: Column(
      children: [
        AssetIcon(Assets.flutter(Assets.item(value)), size: UiConfig.chainIcon),
        const SizedBox(height: 4),
        Text(
          name,
          textAlign: TextAlign.center,
          maxLines: 2,
          style: TextStyle(
            color: Palette.text,
            fontSize: UiConfig.tinyFont,
            fontWeight: isTarget ? FontWeight.w800 : FontWeight.w500,
          ),
        ),
        Text(
          isTarget
              ? Texts.chainTarget
              : onBoard > 0
              ? '$onBoard ${Texts.chainOnBoard}'
              : Texts.levelShort(level),
          style: TextStyle(
            color: isTarget || onBoard > 0 ? Palette.accent : Palette.muted,
            fontSize: UiConfig.tinyFont,
            fontWeight: FontWeight.w700,
          ),
        ),
      ],
    ),
  );
}
