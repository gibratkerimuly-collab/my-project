import 'package:flutter/material.dart';

/// WAYFA colour styles — exact values from the Figma "Color styles" frame.
class WColors {
  WColors._();

  // Core palette (60 / 20 / 10 / 10)
  static const ivory = Color(0xFFF6F2EC); // Warm Ivory — main background
  static const white = Color(0xFFFFFFFF); // Cards
  static const deepBlue = Color(0xFF263746); // Hero overlays, banners, primary text
  static const coral = Color(0xFFE94F35); // Buttons, active nav, prices

  // Supporting palette
  static const sand = Color(0xFFE7D8C6); // Warm surfaces
  static const sage = Color(0xFF82958A); // Nature accents
  static const softGray = Color(0xFFE8E8E5); // Dividers, inactive chips
  static const muted = Color(0xFF777D83); // Secondary text

  // Derived helpers (tints of the palette above, no new hues)
  static const border = Color(0xFFE6E2DC);
  static const coralDisabled = Color(0x66E94F35);
  static const shadow = Color(0x14263746);
  static const scrimTop = Color(0x00263746);
  static const scrimMid = Color(0x33263746);
  static const scrimBottom = Color(0xD9263746);
  static const mapSea = Color(0xFFDEEBEC);
}
