import 'package:flutter/painting.dart';

/// Tüm renkler ve gradyanlar: metalik / parlak tema.
class Palette {
  Palette._();

  // Zemin ve yazı
  static const bg = Color(0xFF0A0B10);
  static const bg2 = Color(0xFF12141C);
  static const text = Color(0xFFE9ECF2);
  static const muted = Color(0xFF9AA3B2);
  static const goldLight = Color(0xFFF7E08A);
  static const goldDark = Color(0xFF1A1408);
  static const goldGlow = Color(0x59C9A227);
  static const border = Color(0x1AFFFFFF);
  static const borderActive = Color(0x99F7E08A);
  static const panelTop = Color(0x14FFFFFF);
  static const panelBottom = Color(0x05FFFFFF);
  static const transparent = Color(0x00000000);

  // Tahta
  static const cell = Color(0x1FFFFFFF);
  static const cellAlt = Color(0x14FFFFFF);
  static const select = goldLight;
  static const generatorDim = Color(0x99000000);
  static const badge = goldDark;
  static const badgeText = Color(0xFFFFF3B8);
  static const generatorBase = [
    Color(0xFF8A6A1F),
    Color(0xFFF7E08A),
    Color(0xFFB8901E),
  ];
  static const generatorBaseStops = [0.0, 0.5, 1.0];

  static const gold = LinearGradient(
    begin: Alignment.topLeft,
    end: Alignment.bottomRight,
    colors: [
      Color(0xFF8A6A1F),
      Color(0xFFF7E08A),
      Color(0xFFC9A227),
      Color(0xFFFFF3B8),
      Color(0xFFB8901E),
    ],
  );

  static const silver = LinearGradient(
    begin: Alignment.topLeft,
    end: Alignment.bottomRight,
    colors: [
      Color(0xFF6F7580),
      Color(0xFFF4F6F9),
      Color(0xFFA9AFB9),
      Color(0xFFFFFFFF),
      Color(0xFF8C929C),
    ],
  );

  static const background = LinearGradient(
    begin: Alignment.topCenter,
    end: Alignment.bottomCenter,
    colors: [bg, bg2],
  );

  static const panel = LinearGradient(
    begin: Alignment.topLeft,
    end: Alignment.bottomRight,
    colors: [panelTop, panelBottom],
  );

  /// Yarım onarılmış yapı için soluk renk matrisi.
  static const halfGreyMatrix = <double>[
    0.6, 0.3, 0.1, 0, 0, //
    0.3, 0.6, 0.1, 0, 0, //
    0.3, 0.3, 0.4, 0, 0, //
    0, 0, 0, 1, 0, //
  ];
}
