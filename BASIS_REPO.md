# Iriga City Mobile — basis repo

Copied on 2026-12-04 from **Pilar City Mobile** (`Pilar-Mobile-App`, `main` at `4e824fa`),
committed files only. Pilar was itself copied from Esperanza Mobile on 2026-12-01; its notes are
kept at the end of this file.

## What was carried over, and what was not

- **Copied:** every tracked file at that commit, with the app directory renamed
  `Pilar-Mobile-App/` → `Iriga-Mobile-App/`.
- **Not copied:** Pilar's git history (and so, transitively, nothing of Esperanza's), and the
  untracked `.playwright-mcp/` and `build/` folders.

## The Iriga pass (owner, 2026-12-04)

- **Name:** Pilar → Iriga throughout code, tests and docs, case-preserved. Home-screen name
  **Iriga City**; full product name **Iriga City Mobile**; Filipino "Lungsod ng Iriga". Package
  `iriga_mobile`; Android `ph.gov.iriga.iriga_mobile`; iOS `ph.gov.iriga.irigaMobile`. Demo ids
  `PIL-` → `IRG-`.
- **Province:** Iriga City is in **Camarines Sur** (Region V, Bicol). The request said "Albay";
  the owner confirmed Camarines Sur. "Pilar, Sorsogon" → "Iriga City, Camarines Sur".
- **Logo:** the City of Iriga official seal with its outer white removed (flood fill from the
  edges, the black ring's anti-aliasing un-matted), in `assets/images/Logo/iriga-seal.png` and
  `assets/images/iriga-seal.png` (500 px, same margins as Pilar's), the poster source
  `tool/placeholder_posters/iriga-seal-source.png` (1200 px) and the launcher-icon sources in
  `tool/icon/`. Android/iOS/web icons regenerated with `dart run flutter_launcher_icons`. The
  notification silhouette (`ic_stat_iriga.xml`) now shows the seal's obelisk on its stepped base
  in place of Pilar's anchor.
- **Colours:** `lib/theme/app_colors.dart`, the owner's "Concept A — Navy and ribbon yellow"
  (design canvas "Iriga City Mobile — Citizen App Concept"): Iriga Navy `#0B2260`, Seal Blue
  `#1447E6`, Sky Tint `#E6ECFF`, Ribbon Yellow `#FFD60A`, Hill Green `#0F6B32`, Seal Red
  `#C81E2B`, Mist `#EEF3FB` (background), Ink Muted `#55617D` (secondary text; slate-500 is
  below AA on Mist). Every Pilar hex in the theme, shadows, status pop-ups, Android colours, web
  manifest, poster and document generators was mapped to its Concept A step.
- **Barangays:** Iriga's 36 (PSGC 051716; San Francisco and San Roque are the two `(Pob.)`).
  The demo resident lives in San Roque (Pob.). `test/no_real_identities_test.dart` passes over
  the exact official barangay names only ("San Ramon" shares a word with a retired name).
- **Map:** home point is OpenStreetMap's "Iriga City Hall" (13.4058 N, 123.4060 E), about 2 km
  south-west of the poblacion centre; demo incidents and evacuation centres sit on the plain west
  of Mt. Iriga. The opening film's map is now Iriga's administrative boundary from OpenStreetMap
  (`assets/images/opening/map.png`, `map_edge.png`, replacing Pilar's traced `.webp` pair).
- **Inland, not coastal:** Pilar's sea, fisherfolk, mangrove, shoreline and PNP Maritime content
  became Iriga's: rice and pili farming (the demo resident's FishR paper is now an RSBSA
  enrollment, `assets/demo_files/rsbsa-registration.jpg`), the Tinagba Festival, tree planting on
  Mt. Iriga, a creek clean-up, creek-flood and landslide advisories. National form options that
  list fisherfolk, and the backend's livelihood list, are unchanged.
- **Phones:** none of Iriga's numbers could be verified (the government sites refused automated
  reads), so City Hall offices are `(054) 000-01xx` and the line agencies (DILG, PAO, PHLPost,
  DAR, COMELEC, Water District, Police, BFP, MTCC) are `(054) 000-02xx (demo)`. Hotlines list
  only 911 and Red Cross 143. `verifyBase` is `https://iriga.example.invalid/verify` until the
  City confirms its domain.
- **Pictures:** every sample photo is new and AI-generated (Figma AI, 2026-12-04): the Balita and
  event photos, welcome pages 2 and 3, the demo resident and the three demo
  accounts' profile photos (see `assets/images/demo/README.md`). The six promo posters and five
  event posters are re-rendered from the Iriga seal and palette; the event posters now carry
  their event's photo. The sample documents (`assets/demo_files/`) are regenerated.
- **City hall:** the real Iriga City Hall, from the owner's photo, AI-enhanced in Canva (same
  building and sign, brighter and cleaner): sign-in, Home's directory card and welcome page 1.
- **Removed:** the four inherited app screenshots at the app root (`screenshot_*.png`,
  `flutter_01.png`). They showed the Esperanza-era app and were referenced by nothing.

## Open for the owner

- The opening film still tells Pilar's story of the sea (a drop, a wave, the land washing into
  view). Iriga is inland; a Mt. Iriga or harvest version would suit it better.
- Confirm the home point (new City Hall vs the old hall by the plaza), the City's real office
  numbers and its website, and publish Iriga's own privacy policy (the bundled one is the old
  app's text renamed).
- `flutter analyze` crashes on the Windows lane when the path holds non-ASCII characters
  (`文档`); `dart analyze lib test integration_test tool` works.

---

## Inherited: the Pilar basis notes (2026-12-01 to 2026-12-02)

Pilar City Mobile was copied from Esperanza Mobile (`Upupapp/Esperanza-Mobile`, `main` at
`415520d`), working tree only, **without** its git history (it holds real residents' data) and
without `Reference_forms/` (real residents' scanned documents). From that pass, still true here:

- **Deliberately left pointing at Esperanza** (real upstream services, not branding): the
  `esperanza-backend`, `esperanza-website` and `Esperanza-Web-Platform-frontend` references, and
  office names that must match what the backend sends.
- **A demo build, no backend:** with no `--dart-define=API_BASE_URL`, the whole app runs on the
  in-app demo backend (`lib/demo/`) and sends nothing to any server. Sign in with **Try the demo
  account**; registration and password reset say they are not open in the demo. `WEB_BASE_URL`
  is empty. When Iriga has a backend, build with `--dart-define=API_BASE_URL=https://.../api/v1`.
- **Lived-in demo:** about eleven months of history in `lib/demo/` (requests, notifications,
  Balita posts, events, tickets, incidents, shelter records, papers), with no visible
  "demo"/"placeholder" wording and no on-image poster labels.
- **Status pop-ups:** the Milagros app's animated "clay" pop-ups for request steps
  (`lib/widgets/status_popup/`, `lib/theme/status_popup_colors.dart`), drawn from the palette.
- **The opening film:** five seconds, then a half-second hold, before the welcome pages
  (`lib/screens/splash/opening_film.dart`, shaders in `shaders/`); a tap skips to the last frame;
  reduce motion shows the last frame briefly. The seal is the app's `SealBadge`, so it flies into
  the welcome pages' header.
- **City offices:** the catalogue's offices are City offices (Office of the City Mayor, City Civil
  Registrar, CSWDO, CDRRMO, ...). National offices keep their real names.
