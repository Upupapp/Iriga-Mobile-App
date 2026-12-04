# Demo sample photos

Pictures the in-app demo backend (`lib/demo/`) shows on the Home banners, Balita
posts, events and the demo resident's profile. They are served as `asset:` URLs
(`lib/utils/app_image.dart`); a real build loads every picture from the server.

**No file here shows a real, identifiable person.** This repository is public
(see `CLAUDE.md`, Privacy).

| File | Source | Used for |
|---|---|---|
| `resident.jpg` | AI-generated (Figma AI, 2026-12-04): a synthetic face | Juan Dela Cruz's profile and Digital ID photo |
| `medical.jpg` | AI-generated | Medical mission event, post 103, banner 1 |
| `cleanup.jpg` | AI-generated | Community clean-up drive around the public market (upcoming) |
| `basketball.jpg` | AI-generated | Mayor's Cup event, post 108 |
| `jobfair.jpg` | AI-generated | Job fair event, post 107 |
| `relief.jpg` | AI-generated | Post 99 (flood relief) |
| `rain.jpg` | AI-generated | Post 102 (rainfall advisory) |
| `dokyu.jpg` | AI-generated | Banner 2 (Dokyu) |
| `paskuhan.jpg` | AI-generated (no people) | Paskuhan event, post 101, banner 3 |

Every picture in this folder was generated for Iriga on 2026-12-04 (Figma AI, `gpt-image-2.5-flare`);
none is Pilar's. Resized to 1200 × 800 (`paskuhan.jpg` 1480 × 634, the portrait 640 px), JPEG
quality 82.

Past events (AI-generated, 2026-12-04), each also on its Balita post where it has one:

| File | Used for |
|---|---|
| `brigada.jpg` | Brigada Eskwela at San Roque Elementary School |
| `vaccination.jpg` | Catch-up vaccination for children under 5, post 87 |
| `jobfair-midyear.jpg` | Mid-year Job Fair, post 89 |
| `bloodletting.jpg` | Dugtong-Buhay Bloodletting Drive |
| `pili-processing.jpg` | Pili nut and coconut product processing training for farming families |
| `cleanup-river.jpg` | River clean-up drive along the San Roque creek, post 95 |
| `fiesta-parade.jpg` | Tinagba Festival harvest parade (decorated carts and floats), post 96 |
| `tree-planting.jpg` | Tree planting on the lower slopes of Mt. Iriga, post 98 |
| `barangay-assembly.jpg` | Barangay Assembly Day |

## Other AI-generated pictures (2026-12-04)

Outside this folder, also generated with Figma AI for Iriga, except the city hall. None shows a
real person.

| File | Used for |
|---|---|
| `../welcome/page_2_bg.jpg` | Welcome page 2 until 2026-12-04; no longer bundled (the welcome pages now draw their pictures), kept for the owner to decide |
| `../welcome/page_3_bg.jpg` | Welcome page 3 until 2026-12-04 (Gemini 3.1 Flash Image); no longer bundled, kept for the owner to decide |
| `../municipal_hall.jpg`, `../iriga_town_hall.jpg`, `../rectangle_cityhall.jpg`, `../welcome/page_1_bg.jpg` | The real Iriga City Hall: the owner's photo (2026-12-04), AI-enhanced in Canva (brighter, cleaner; the same building and sign). Sign-in and Home's directory card (`welcome/page_1_bg.jpg`, welcome page 1 until 2026-12-04, is no longer bundled) |
| `../Perlita Profile.png`, `../Nicanor Sarmiento.png`, `../Anacleto Dimaculangan.png` | The three demo accounts' profile photos: synthetic faces, in place of the initials avatars `tool/demo_identity_art/generate.py` draws (rerunning it overwrites them) |
