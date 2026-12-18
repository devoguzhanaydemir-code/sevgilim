import 'package:flutter/painting.dart';

/// Tüm renkler: "gündüz sahili" teması. Sitedeki static/css/site.css
/// :root değişkenleriyle aynı değerler.
class Palette {
  Palette._();

  // Temel tonlar (site.css ile birebir)
  static const _sky50 = Color(0xFFF3F7FA); // --bg
  static const _white = Color(0xFFFFFFFF); // --surface
  static const _mist = Color(0xFFEEF3F7); // --surface-2
  static const _line = Color(0xFFD9E2EA); // --border
  static const _ink = Color(0xFF0F1B2D); // --text
  static const _slate = Color(0xFF5A6B7F); // --text-2
  static const _sea = Color(0xFF0E7490); // --accent
  static const _seaLight = Color(0xFF0EA5C6); // --accent-2
  static const _seaSoft = Color(0xFFE3F4F8); // --accent-soft
  static const _sandLight = Color(0xFFFDF3DC);
  static const _sand = Color(0xFFF2DDA8);
  static const _sandDark = Color(0xFFE0BD72);

  // Zemin, yüzey, yazı
  static const bg = _sky50;
  static const surface = _white;
  static const surfaceAlt = _mist;
  static const text = _ink;
  static const muted = _slate;
  static const border = _line;
  static const transparent = Color(0x00000000);
  static const shadow = Color(0x140F1B2D);

  // Vurgu
  static const accent = _sea;
  static const accentSoft = _seaSoft;
  static const onAccent = _white;
  static const accentGlow = Color(0x330E7490);
  static const borderActive = _sea;

  // Tahta
  // Tahta: koyu-orta deniz tonu. Açık renkli eşyalar (gri balık, beyaz
  // alet, cam bardak) açık zeminde kayboluyordu; koyu zeminde öne çıkar.
  static const boardBg = Color(0xFF155A6B);
  static const cell = Color(0xFF1F7187);
  static const cellAlt = Color(0xFF1A6679);
  static const select = _sand;
  static const generatorDim = Color(0x990F1B2D);
  static const badge = _ink;
  static const badgeText = _white;
  static const generatorBase = [_sandLight, _sand, _sandDark];
  static const generatorBaseStops = [0.0, 0.55, 1.0];

  // Eşya ikonları: her renk her zeminde okunsun diye kontur + gölge
  static const itemOutline = Color(0xF20B1422);
  static const itemShadow = Color(0x590B1422);

  // Kasaba haritası
  static const townMarker = _white;
  static const townMarkerFill = Color(0x40FFFFFF);
  static const townDust = Color(0xCCE8DCC0);
  static const townSea = Color(0xFFAEE6F7);
  static const townLand = Color(0xFF2ECC71);

  // Gradyanlar
  static const accentGradient = LinearGradient(
    begin: Alignment.topLeft,
    end: Alignment.bottomRight,
    colors: [_seaLight, _sea],
  );

  static const disabledGradient = LinearGradient(colors: [_line, _line]);

  static const background = LinearGradient(
    begin: Alignment.topCenter,
    end: Alignment.bottomCenter,
    colors: [Color(0xFFE6F3F8), _sky50],
  );

  /// Yarım onarılmış yapı için soluk renk matrisi.
  static const halfGreyMatrix = <double>[
    0.6, 0.3, 0.1, 0, 0, //
    0.3, 0.6, 0.1, 0, 0, //
    0.3, 0.3, 0.4, 0, 0, //
    0, 0, 0, 1, 0, //
  ];
}
