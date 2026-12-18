import 'package:flutter/material.dart';

import '../config/palette.dart';
import '../config/ui_config.dart';

/// Ortak metalik arayüz parçaları. Renkler [Palette], boyutlar [UiConfig].

/// Metalik gradyanlı yazı.
class MetalText extends StatelessWidget {
  const MetalText(
    this.text, {
    super.key,
    this.size = UiConfig.titleFont,
    this.gradient = Palette.gold,
  });

  final String text;
  final double size;
  final Gradient gradient;

  @override
  Widget build(BuildContext context) => ShaderMask(
    shaderCallback: gradient.createShader,
    child: Text(
      text,
      style: TextStyle(
        fontSize: size,
        fontWeight: FontWeight.w800,
        color: Colors.white,
      ),
    ),
  );
}

/// Yarı saydam, ince kenarlı panel.
class MetalPanel extends StatelessWidget {
  const MetalPanel({
    super.key,
    required this.child,
    this.padding = const EdgeInsets.all(10),
    this.highlight = false,
  });

  final Widget child;
  final EdgeInsets padding;
  final bool highlight;

  @override
  Widget build(BuildContext context) => Container(
    padding: padding,
    decoration: BoxDecoration(
      borderRadius: BorderRadius.circular(UiConfig.panelRadius),
      gradient: Palette.panel,
      border: Border.all(
        color: highlight ? Palette.borderActive : Palette.border,
      ),
    ),
    child: child,
  );
}

/// Altın gradyanlı buton; [onPressed] null ise gümüş ve sönük.
class MetalButton extends StatelessWidget {
  const MetalButton({
    super.key,
    required this.label,
    required this.onPressed,
    this.icon,
    this.compact = false,
  });

  final String label;
  final VoidCallback? onPressed;
  final Widget? icon;
  final bool compact;

  @override
  Widget build(BuildContext context) {
    final enabled = onPressed != null;
    final radius = BorderRadius.circular(UiConfig.pillRadius);
    return Opacity(
      opacity: enabled ? 1 : 0.4,
      child: Material(
        color: Colors.transparent,
        child: InkWell(
          onTap: onPressed,
          borderRadius: radius,
          child: Ink(
            padding: EdgeInsets.symmetric(
              horizontal: compact ? 10 : 16,
              vertical: compact ? 6 : 9,
            ),
            decoration: BoxDecoration(
              gradient: enabled ? Palette.gold : Palette.silver,
              borderRadius: radius,
              boxShadow: enabled
                  ? const [
                      BoxShadow(
                        color: Palette.goldGlow,
                        blurRadius: UiConfig.buttonGlowBlur,
                        offset: Offset(0, UiConfig.buttonGlowY),
                      ),
                    ]
                  : null,
            ),
            child: Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                if (icon != null) ...[icon!, const SizedBox(width: 6)],
                Text(
                  label,
                  style: TextStyle(
                    color: Palette.goldDark,
                    fontWeight: FontWeight.w800,
                    fontSize: compact
                        ? UiConfig.buttonFontCompact
                        : UiConfig.buttonFont,
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

/// Asset görselini kutuya sığdırarak gösterir.
class AssetIcon extends StatelessWidget {
  const AssetIcon(this.path, {super.key, required this.size});

  final String path;
  final double size;

  @override
  Widget build(BuildContext context) => SizedBox(
    width: size,
    height: size,
    child: Image.asset(
      path,
      fit: BoxFit.contain,
      filterQuality: FilterQuality.medium,
    ),
  );
}

/// İkon + sayı rozeti (para, yıldız).
class CounterChip extends StatelessWidget {
  const CounterChip({super.key, required this.icon, required this.value});

  final String icon;
  final int value;

  @override
  Widget build(BuildContext context) => MetalPanel(
    padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
    child: Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        AssetIcon(icon, size: UiConfig.counterIcon),
        const SizedBox(width: 6),
        Text(
          '$value',
          style: const TextStyle(
            color: Palette.text,
            fontWeight: FontWeight.w700,
          ),
        ),
      ],
    ),
  );
}

/// Ekranın ortak iskeleti: gradyan zemin, güvenli alan, en fazla genişlik.
class ScreenFrame extends StatelessWidget {
  const ScreenFrame({super.key, required this.child});

  final Widget child;

  @override
  Widget build(BuildContext context) => Scaffold(
    backgroundColor: Palette.bg,
    body: DecoratedBox(
      decoration: const BoxDecoration(gradient: Palette.background),
      child: SafeArea(
        child: Center(
          child: ConstrainedBox(
            constraints: const BoxConstraints(
              maxWidth: UiConfig.maxContentWidth,
            ),
            child: child,
          ),
        ),
      ),
    ),
  );
}
