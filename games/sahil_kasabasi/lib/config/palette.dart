import 'package:flutter/painting.dart';

/// Tüm renkler ve gradyanlar. Sitedeki tasarım sistemiyle aynı:
/// koyu nötr (zinc) + tek vurgu (amber). Bkz. static/css/site.css :root.
class Palette {
  Palette._();

  // Temel tonlar (site.css ile birebir)
  static const _zinc950 = Color(0xFF09090B);
  static const _zinc900 = Color(0xFF18181B);
  static const _zinc850 = Color(0xFF1F1F23);
  static const _zinc800 = Color(0xFF27272A);
  static const _zinc700 = Color(0xFF3F3F46);
  static const _zinc400 = Color(0xFFA1A1AA);
  static const _zinc50 = Color(0xFFFAFAFA);
  static const _amber = Color(0xFFF59E0B);
  static const _amberLight = Color(0xFFFDE68A);
  static const _amberDark = Color(0xFFB45309);
  static const _amberInk = Color(0xFF1C1205);

  // Zemin ve yazı
  static const bg = _zinc950;
  static const bg2 = _zinc950;
  static const text = _zinc50;
  static const muted = _zinc400;
  static const goldLight = _amber;
  static const goldDark = _amberInk;
  static const goldGlow = Color(0x40F59E0B);
  static const border = _zinc800;
  static const borderActive = _amber;
  static const panelTop = _zinc900;
  static const panelBottom = _zinc900;
  static const transparent = Color(0x00000000);

  // Tahta
  static const cell = _zinc900;
  static const cellAlt = _zinc850;
  static const select = _amber;
  static const generatorDim = Color(0xB309090B);
  static const badge = _zinc950;
  static const badgeText = _amber;
  static const generatorBase = [_amberDark, _amber, _amberLight];
  static const generatorBaseStops = [0.0, 0.6, 1.0];

  /// Vurgu: butonlar, başlık yazısı, aktif durumlar.
  static const gold = LinearGradient(
    begin: Alignment.topLeft,
    end: Alignment.bottomRight,
    colors: [_amber, Color(0xFFFBBF24)],
  );

  /// Pasif buton.
  static const silver = LinearGradient(colors: [_zinc700, _zinc700]);

  static const background = LinearGradient(
    begin: Alignment.topCenter,
    end: Alignment.bottomCenter,
    colors: [bg, bg2],
  );

  static const panel = LinearGradient(colors: [panelTop, panelBottom]);

  /// Yarım onarılmış yapı için soluk renk matrisi.
  static const halfGreyMatrix = <double>[
    0.6, 0.3, 0.1, 0, 0, //
    0.3, 0.6, 0.1, 0, 0, //
    0.3, 0.3, 0.4, 0, 0, //
    0, 0, 0, 1, 0, //
  ];
}
