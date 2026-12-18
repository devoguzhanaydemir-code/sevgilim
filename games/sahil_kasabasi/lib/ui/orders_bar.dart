import 'package:flutter/material.dart';

import '../assets.dart';
import '../config/palette.dart';
import '../config/texts.dart';
import '../config/ui_config.dart';
import '../state/cell_value.dart';
import '../state/game_state.dart';
import '../state/order.dart';
import 'chain_sheet.dart';
import 'theme.dart';

/// Aktif siparişler; eşyalar tahtadaysa "Teslim et" açılır.
class OrdersBar extends StatelessWidget {
  const OrdersBar({super.key, required this.state});

  final GameState state;

  @override
  Widget build(BuildContext context) => ListenableBuilder(
    listenable: state,
    builder: (context, _) {
      final orders = state.orders;
      return Padding(
        padding: const EdgeInsets.symmetric(horizontal: 10),
        child: Row(
          children: [
            for (var i = 0; i < orders.length; i++)
              Expanded(
                child: Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 4),
                  child: _OrderCard(
                    order: orders[i],
                    ready: state.canFulfill(orders[i]),
                    onDeliver: () => state.fulfill(i),
                    onItemTap: (item) => showChainSheet(
                      context,
                      state: state,
                      targetValue: item,
                    ),
                  ),
                ),
              ),
          ],
        ),
      );
    },
  );
}

class _OrderCard extends StatelessWidget {
  const _OrderCard({
    required this.order,
    required this.ready,
    required this.onDeliver,
    required this.onItemTap,
  });

  final Order order;
  final bool ready;
  final VoidCallback onDeliver;
  final ValueChanged<String> onItemTap;

  static const _reward = TextStyle(
    color: Palette.text,
    fontSize: UiConfig.smallFont,
    fontWeight: FontWeight.w700,
  );

  @override
  Widget build(BuildContext context) => SurfacePanel(
    highlight: ready,
    padding: const EdgeInsets.all(8),
    child: Column(
      children: [
        Text(
          order.customer,
          style: const TextStyle(
            color: Palette.muted,
            fontSize: UiConfig.smallFont,
            fontWeight: FontWeight.w600,
          ),
        ),
        const SizedBox(height: 6),
        Row(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            for (final item in order.items)
              Tooltip(
                message: parseItem(item)?.name ?? item,
                child: InkWell(
                  borderRadius: BorderRadius.circular(UiConfig.buttonRadius),
                  onTap: () => onItemTap(item),
                  child: Padding(
                    padding: const EdgeInsets.all(2),
                    child: AssetIcon(
                      Assets.flutter(Assets.item(item)),
                      size: UiConfig.orderItemIcon,
                    ),
                  ),
                ),
              ),
          ],
        ),
        const SizedBox(height: 6),
        Row(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            AssetIcon(Assets.flutter(Assets.coin), size: UiConfig.rewardIcon),
            Text(' ${order.coins}  ', style: _reward),
            AssetIcon(Assets.flutter(Assets.star), size: UiConfig.rewardIcon),
            Text(' ${order.stars}', style: _reward),
          ],
        ),
        const SizedBox(height: 6),
        AccentButton(
          label: Texts.deliver,
          compact: true,
          onPressed: ready ? onDeliver : null,
        ),
      ],
    ),
  );
}
