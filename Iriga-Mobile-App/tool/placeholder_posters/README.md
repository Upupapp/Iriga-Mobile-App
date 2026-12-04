# Placeholder promo posters

Six posters in `assets/images/` are **placeholders**, drawn from the Iriga city seal and the
Iriga palette (owner, 2026-12-01). They replaced the inherited Esperanza art, which showed
Esperanza's seal, its town hall and its mayor.

| File | Where it shows |
|---|---|
| `Home_Banner.png` | Pop-up after entering Home |
| `Dokyu Tab.png`, `Tulong Tab.png`, `Balita Tab.png`, `Balita tab_Events.png` | Pop-up on first opening each tab |
| `Emergency.png` | Declared and shipped, not shown (see `root_shell.dart`) |

They carry no "placeholder" label (owner, 2026-12-02: no dev notes in the demo), so keep
this list as the record of which posters are stand-ins. Replace them with the LGU's approved
artwork when it exists, at the same 2:3 portrait size (1024 × 1536).

They contain no people, officials, phone numbers or slogans: nothing that could be mistaken
for an official statement of the City.

## Regenerating

Windows only: `System.Drawing`, Segoe UI and Segoe Fluent Icons.

```powershell
powershell -NoProfile -File tool\placeholder_posters\posters.ps1            # overwrites assets/images/
powershell -NoProfile -File tool\placeholder_posters\posters.ps1 -OutDir C:\temp\posters
```

- `posters.ps1` holds the copy and the icons for each poster.
- `PosterTool.cs` holds the layout.
- `iriga-seal-source.png` is the full-resolution seal with its outer white removed. It is a
  build-time source only and is not declared in `pubspec.yaml`.

## Event posters

`events.ps1` draws the five event posters (`Event 1.png`, `Eventt 1.2.png`, `Event 1.3.png`,
`Event 2.jpg`, `Event 3.png`) to match `MockCatalog.events` and the demo backend's events. Since
2026-12-04 each one shows its event's AI-generated photo from `assets/images/demo/` in the disc
(`EventSpec.Photo`); without a photo the disc falls back to the category icon.

```powershell
powershell -NoProfile -File tool\placeholder_posters\events.ps1
```
