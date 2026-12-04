import 'package:flutter/material.dart';

import 'app_colors.dart';

/// The opening film's illustration colours (lib/screens/splash/opening_film.dart):
/// "Tinagba", a paper-cut pop-up of Iriga's harvest morning (2026-12-04).
///
/// The film opens out of the launch screen's Iriga Navy and ends on the
/// palette's gold; these are the paper stock its sky, Mount Iriga, Lake Buhi,
/// rice terraces, carabao cart and bunting are cut from. They belong to the
/// artwork, not to the interface: never use them for UI.
class OpeningColors {
  OpeningColors._();

  // The palette's own colours, as the film names them.
  static const navy = AppColors.navy900;
  static const ink = AppColors.navy950;
  static const gold = AppColors.gold500;
  static const blue = AppColors.brand500;

  // The morning sky, top to horizon, and the sun.
  static const skyTop = Color(0xFF8CCBE6);
  static const skyLow = Color(0xFFFFE6B8);
  static const sun = Color(0xFFFFC53D);
  static const sunRay = Color(0xFFFFD873);

  /// Paper: the cream of clouds, the rosette and the veil behind the name.
  static const paper = Color(0xFFFFF7E6);

  /// The soft shadow under every paper layer.
  static const paperShadow = Color(0xFF3B2A12);

  // Mount Iriga, the ridge behind it and the hills before it.
  static const ridgeFar = Color(0xFF8DB8A8);
  static const mountain = Color(0xFF3F8F68);
  static const crater = Color(0xFF6FB48A);
  static const hillNear = Color(0xFF2E7352);

  // Lake Buhi and the sinarapan that leap from it.
  static const lake = Color(0xFF4AA3C8);
  static const lakeLight = Color(0xFF9AD3E8);
  static const fish = Color(0xFFDDEBF2);
  static const fishStripe = Color(0xFF5F8FAA);

  // The rice terraces, young green to ripe gold.
  static const riceYoung = Color(0xFF86B84A);
  static const riceRipe = Color(0xFFE8B638);
  static const riceDeep = Color(0xFFCF9420);
  static const riceNear = Color(0xFF5E9B3C);
  static const riceStalk = Color(0xFF8A5E14);

  // The Tinagba cart and its carabao.
  static const carabao = Color(0xFF555A67);
  static const carabaoLight = Color(0xFF7C8291);
  static const horn = Color(0xFFEADFC8);
  static const wood = Color(0xFF9C6A3A);
  static const woodDark = Color(0xFF6E4622);

  // Bunting, confetti and the cart's flowers.
  static const flagRed = Color(0xFFE0483E);
  static const flagGold = Color(0xFFFFC53D);
  static const flagBlue = Color(0xFF2F6FE0);
  static const flagGreen = Color(0xFF3FA66B);

  /// The name's motto, in a gold dark enough to read on paper.
  static const mottoInk = AppColors.amber700;
}
