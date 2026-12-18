import 'package:flutter/material.dart';

import '../config/palette.dart';
import '../config/ui_config.dart';

/// Ortak arayüz parçaları. Renkler [Palette], boyutlar [UiConfig].

/// Başlık yazısı; istenirse gradyanlı.
class TitleText extends StatelessWidget {
  const TitleText(
    this.text, {
    super.key,
    this.size = UiConfig.titleFont,
    this.accent = false,
  });

  final String text;
  final double size;
  final bool accent;

  @override
  Widget build(BuildContext context) {
    final label = Text(
      text,
      style: TextStyle(
        fontSize: size,
        fontWeight: FontWeight.w800,
        letterSpacing: -0.2,
        color: accent ? Colors.white : Palette.text,
      ),
    );
    if (!accent) return label;
    return ShaderMask(
      shaderCallback: Palette.accentGradient.createShader,
      child: label,
    );
  }
}

/// Beyaz yüzey, ince kenar, yumuşak gölge: zeminden net ayrılır.
class SurfacePanel extends StatelessWidget {
  const SurfacePanel({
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
      color: Palette.surface,
      borderRadius: BorderRadius.circular(UiConfig.panelRadius),
      border: Border.all(
        color: highlight ? Palette.borderActive : Palette.border,
        width: highlight ? 2 : 1,
      ),
      boxShadow: const [
        BoxShadow(
          color: Palette.shadow,
          blurRadius: UiConfig.panelShadowBlur,
          offset: Offset(0, UiConfig.panelShadowY),
        ),
      ],
    ),
    child: child,
  );
}

/// Vurgu butonu; [onPressed] null ise sönük.
class AccentButton extends StatelessWidget {
  const AccentButton({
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
    final radius = BorderRadius.circular(UiConfig.buttonRadius);
    return Opacity(
      opacity: enabled ? 1 : 0.6,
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
              gradient: enabled
                  ? Palette.accentGradient
                  : Palette.disabledGradient,
              borderRadius: radius,
              boxShadow: enabled
                  ? const [
                      BoxShadow(
                        color: Palette.accentGlow,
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
                    color: enabled ? Palette.onAccent : Palette.muted,
                    fontWeight: FontWeight.w700,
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

/// Asset görselini kutuya sığdırarak gösterir. [outlined] açıkken
/// tahtadaki taşlar gibi koyu kontur + gölge alır: açık renkli ikonlar
/// açık zeminde kaybolmaz.
class AssetIcon extends StatelessWidget {
  const AssetIcon(
    this.path, {
    super.key,
    required this.size,
    this.outlined = true,
  });

  final String path;
  final double size;
  final bool outlined;

  static const _directions = [
    Offset(1, 0),
    Offset(0.7071, 0.7071),
    Offset(0, 1),
    Offset(-0.7071, 0.7071),
    Offset(-1, 0),
    Offset(-0.7071, -0.7071),
    Offset(0, -1),
    Offset(0.7071, -0.7071),
  ];

  Widget _image([Color? tint]) => Image.asset(
    path,
    width: size,
    height: size,
    fit: BoxFit.contain,
    filterQuality: FilterQuality.medium,
    color: tint,
    colorBlendMode: tint == null ? null : BlendMode.srcIn,
  );

  @override
  Widget build(BuildContext context) {
    if (!outlined) return SizedBox.square(dimension: size, child: _image());
    final o = (size * UiConfig.iconOutlineRatio).clamp(
      UiConfig.iconOutlineMin,
      UiConfig.iconOutlineMax,
    );
    return SizedBox.square(
      dimension: size,
      child: Stack(
        clipBehavior: Clip.none,
        children: [
          Transform.translate(
            offset: Offset(0, o * UiConfig.iconShadowFactor),
            child: _image(Palette.itemShadow),
          ),
          for (final d in _directions)
            Transform.translate(
              offset: d * o,
              child: _image(Palette.itemOutline),
            ),
          _image(),
        ],
      ),
    );
  }
}

/// İkon + sayı rozeti (para, yıldız).
class CounterChip extends StatelessWidget {
  const CounterChip({super.key, required this.icon, required this.value});

  final String icon;
  final int value;

  @override
  Widget build(BuildContext context) => SurfacePanel(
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

/// Ekranın ortak iskeleti: zemin, güvenli alan, en fazla genişlik.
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
