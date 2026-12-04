import 'dart:ui';

/// Iriga's city boundary and its 36 barangays, traced from a map of the city
/// (2026-12-04), in the tracing's own pixels: x east, y south. The opening
/// film builds its 3D model from these, and the first welcome page draws the
/// same outline behind the Digital ID.
///
/// Only the shape and the barangays' rough places; nothing here is survey
/// accurate, and nothing is a person's address.
abstract final class IrigaMap {
  /// The boundary, clockwise from the north-west corner.
  static const boundary = <Offset>[
  Offset(738, 60),
  Offset(800, 50),
  Offset(830, 122),
  Offset(935, 74),
  Offset(1010, 152),
  Offset(1095, 127),
  Offset(1170, 190),
  Offset(1150, 240),
  Offset(1100, 265),
  Offset(1095, 300),
  Offset(1080, 350),
  Offset(1068, 440),
  Offset(1050, 525),
  Offset(1048, 600),
  Offset(1050, 680),
  Offset(1010, 745),
  Offset(1015, 800),
  Offset(1028, 830),
  Offset(1028, 908),
  Offset(960, 888),
  Offset(940, 945),
  Offset(972, 990),
  Offset(910, 1045),
  Offset(860, 1035),
  Offset(765, 1060),
  Offset(760, 1095),
  Offset(710, 1145),
  Offset(690, 1100),
  Offset(686, 1060),
  Offset(660, 1040),
  Offset(635, 1025),
  Offset(660, 960),
  Offset(690, 900),
  Offset(690, 820),
  Offset(668, 760),
  Offset(670, 700),
  Offset(660, 660),
  Offset(640, 620),
  Offset(632, 572),
  Offset(655, 530),
  Offset(690, 480),
  Offset(720, 465),
  Offset(725, 420),
  Offset(740, 380),
  Offset(755, 335),
  Offset(790, 300),
  Offset(795, 245),
  Offset(790, 190),
  Offset(760, 140),
  Offset(728, 100),
  ];

  /// One point per barangay (36).
  static const barangays = <Offset>[
  Offset(920, 172),
  Offset(945, 220),
  Offset(1100, 180),
  Offset(865, 276),
  Offset(1020, 298),
  Offset(878, 336),
  Offset(890, 424),
  Offset(708, 567),
  Offset(744, 703),
  Offset(1020, 700),
  Offset(797, 765),
  Offset(945, 781),
  Offset(866, 825),
  Offset(848, 859),
  Offset(985, 860),
  Offset(925, 932),
  Offset(676, 1013),
  Offset(760, 640),
  Offset(790, 610),
  Offset(730, 620),
  Offset(812, 660),
  Offset(770, 690),
  Offset(700, 650),
  Offset(850, 690),
  Offset(900, 700),
  Offset(720, 760),
  Offset(760, 830),
  Offset(820, 900),
  Offset(730, 900),
  Offset(780, 960),
  Offset(860, 990),
  Offset(710, 1070),
  Offset(760, 450),
  Offset(745, 520),
  Offset(800, 380),
  Offset(1060, 220),
  ];

  /// The town centre (Francia and San Nicolas), where the barangays' lights
  /// begin and their links end.
  static const hub = Offset(745, 640);

  /// Mount Iriga's summit, in the north-east of the city.
  static const mountain = Offset(955, 490);

  /// The tracing's centre, placed at the origin.
  static const centre = Offset(901, 598);
}
