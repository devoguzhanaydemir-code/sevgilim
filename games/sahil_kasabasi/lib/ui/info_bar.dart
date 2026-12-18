import 'dart:async';

import 'package:flutter/material.dart';

import '../assets.dart';
import '../config/game_config.dart';
import '../config/palette.dart';
import '../config/texts.dart';
import '../config/ui_config.dart';
import '../state/cell_value.dart';
import '../state/game_state.dart';
import 'theme.dart';

/// Seçili eşya/üretici bilgisi ve eylemi (sat, doldur).
class InfoBar extends StatefulWidget {
  const InfoBar({super.key, required this.state});

  final GameState state;

  @override
  State<InfoBar> createState() => _InfoBarState();
}

class _InfoBarState extends State<InfoBar> {
  late final Timer _tick;

  @override
  void initState() {
    super.initState();
    // Bekleme sayacı için saniyede bir yenile.
    _tick = Timer.periodic(const Duration(seconds: 1), (_) {
      if (mounted) setState(() {});
    });
  }

  @override
  void dispose() {
    _tick.cancel();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => ListenableBuilder(
    listenable: widget.state,
    builder: (context, _) => Padding(
      padding: const EdgeInsets.fromLTRB(14, 6, 14, 12),
      child: SurfacePanel(
        padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
        child: SizedBox(height: UiConfig.infoBarHeight, child: _content()),
      ),
    ),
  );

  Widget _content() {
    final s = widget.state;
    final i = s.selectedCell;
    final value = i == null ? null : s.cellAt(i);
    if (value == null) {
      return const Align(
        alignment: Alignment.centerLeft,
        child: Text(
          Texts.hintEmpty,
          style: TextStyle(color: Palette.muted, fontSize: UiConfig.hintFont),
        ),
      );
    }

    final gen = generatorOf(value);
    if (gen != null) {
      final charges = s.chargesOf(gen.id);
      return _row(
        icon: Assets.generator(gen.id),
        title: gen.name,
        subtitle: charges > 0
            ? Texts.generatorReady(charges, GameConfig.generatorCharges)
            : Texts.generatorResting(s.cooldownLeftSeconds(gen.id)),
        action: charges > 0
            ? null
            : AccentButton(
                label: Texts.recharge(GameConfig.rechargeCoinCost),
                compact: true,
                icon: _coinIcon,
                onPressed: s.coins >= GameConfig.rechargeCoinCost
                    ? () => s.rechargeGenerator(gen.id)
                    : null,
              ),
      );
    }

    final info = parseItem(value);
    if (info == null) return const SizedBox.shrink();
    return _row(
      icon: Assets.item(value),
      title: info.name,
      subtitle: info.isMax
          ? Texts.itemMax(info.chain.name)
          : Texts.itemLevel(info.chain.name, info.level, info.chain.maxLevel),
      action: AccentButton(
        label: Texts.sell(s.sellValue(value)),
        compact: true,
        icon: _coinIcon,
        onPressed: s.sellSelected,
      ),
    );
  }

  static final _coinIcon = AssetIcon(
    Assets.flutter(Assets.coin),
    size: UiConfig.buttonIcon,
  );

  Widget _row({
    required String icon,
    required String title,
    required String subtitle,
    Widget? action,
  }) => Row(
    children: [
      AssetIcon(Assets.flutter(icon), size: UiConfig.infoIcon),
      const SizedBox(width: 12),
      Expanded(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Text(
              title,
              style: const TextStyle(
                color: Palette.text,
                fontWeight: FontWeight.w800,
                fontSize: UiConfig.bodyFont,
              ),
            ),
            Text(
              subtitle,
              style: const TextStyle(
                color: Palette.muted,
                fontSize: UiConfig.smallFont,
              ),
            ),
          ],
        ),
      ),
      ?action,
    ],
  );
}
