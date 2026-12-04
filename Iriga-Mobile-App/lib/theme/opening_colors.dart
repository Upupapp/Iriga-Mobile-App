import 'package:flutter/material.dart';

import 'app_colors.dart';

/// The opening film's illustration colours (lib/screens/splash/opening_film.dart),
/// from the owner's "Iriga Opening Animation" design (2026-12-01).
///
/// The film is drawn in the Iriga palette ([AppColors]: Iriga Navy, Iriga
/// Blue, Sky Tint, Ribbon Yellow, Hill Green); these are only the extra
/// shades its painted dawn, mountain, fish, rice, palm, water drop and light
/// need. They belong to
/// the artwork, not to the interface: never use them for UI.
class OpeningColors {
  OpeningColors._();

  // The palette's own colours, as the film names them.
  static const navy = AppColors.navy900;
  static const cloud = AppColors.brand50;
  static const blue = AppColors.brand400;
  static const gold = AppColors.gold500;
  static const green = AppColors.emerald500;

  /// The lake without shaders: the horizon's blue into the deep.
  static const seaFallbackTop = Color(0xFF123F7A);
  static const seaFallbackDeep = Color(0xFF061A3D);

  /// The water drop's lit side.
  static const dropLight = Color(0xFF78B4EB);

  /// The gold flare's hot centre.
  static const flareCore = Color(0xFFFFF3D6);

  /// Shadows: under the seal, and behind the name and tagline.
  static const shade = Color(0xFF020A1E);
  static const textShade = Color(0xFF030E24);

  // Dawn over Lake Buhi: the sky warming from the horizon up.
  static const dawnHigh = Color(0xFF6B4FA8);
  static const dawnLow = Color(0xFFF59E5B);

  // Mount Iriga: night blue at first light, green once the day is up, and
  // the breach's inner face.
  static const mountainNightTop = Color(0xFF173C7A);
  static const mountainNightBase = Color(0xFF071A45);
  static const mountainDayTop = Color(0xFF2F8A62);
  static const mountainDayBase = Color(0xFF0F4A3A);
  static const breachDay = Color(0xFF6E8A4A);

  /// A sinarapan's back, between its flashes.
  static const fishBody = Color(0xFF9FC4E8);

  // Rice: leaves dark to light, the stem into the ripe head, the grains.
  static const riceLeafDark = Color(0xFF0C5A3C);
  static const riceLeafLight = Color(0xFF5FBF8F);
  static const riceLeafEdge = Color(0xFFD2F5E1);
  static const riceStemBase = Color(0xFF2F7F4F);
  static const riceStemMid = Color(0xFF8FA94A);
  static const riceHead = Color(0xFFC9A44A);
  static const grainHusk = Color(0xFFB9822A);
  static const grainShine = Color(0xFFFFE8AA);

  // Palm: the back frond in shade, the front one in light.
  static const palmRachisShade = Color(0xFF0E5A3D);
  static const palmRachisLight = Color(0xFF2A8A5C);
  static const palmLeafShadeA = Color(0xFF0D5F40);
  static const palmLeafShadeB = Color(0xFF0A4A33);
  static const palmLeafLight = Color(0xFF2FA874);
  static const palmEdgeShade = Color(0xFFAAE6C8);
  static const palmEdgeLight = Color(0xFFD7FAE8);
}
