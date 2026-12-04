# Placeholder EVENT posters for Iriga City Mobile (2026-12-01). Windows only.
# They match the demo backend's events (lib/demo/data/content_demo.dart) and
# MockCatalog.events, by file name. See README.md here.
#
#   powershell -NoProfile -File tool\placeholder_posters\events.ps1
#
# Writes straight over the five event images in assets/images/ unless -OutDir is given.
param([string]$OutDir)
$sp = Split-Path -Parent $MyInvocation.MyCommand.Path
if (-not $OutDir) { $OutDir = (Resolve-Path (Join-Path $sp '..\..\assets\images')).Path }
Add-Type -ReferencedAssemblies System.Drawing -Path "$sp\PosterTool.cs"
$seal = "$sp\iriga-seal-source.png"

function G([string]$hex) { [string][char][Convert]::ToInt32($hex, 16) }

function E($file, $category, $title, $tagline, $venue, $glyph, $accent, $photo = $null) {
  $s = New-Object EventSpec
  $s.OutPath = Join-Path $OutDir $file; $s.Category = $category; $s.Title = $title; $s.Tagline = $tagline
  $s.Venue = $venue; $s.Glyph = (G $glyph); $s.Accent = $accent
  if ($photo) { $s.Photo = (Resolve-Path (Join-Path $sp "..\..\assets\images\demo\$photo")).Path }
  [PosterTool]::RenderEvent($s, $seal)
  "wrote $file"
}

E 'Event 1.png' 'KALUSUGAN' 'Libreng Medical at Dental Mission' 'Libreng konsulta, gamot at bunot ng ngipin.' 'Rural Health Unit, Poblacion' 'E95E' ([PosterTool]::Green) 'medical.jpg'
E 'Eventt 1.2.png' 'KOMUNIDAD' 'Community Clean-up Drive' 'Sama-sama nating linisin ang ating lungsod.' 'Iriga Public Market, Poblacion' 'E8BE' ([PosterTool]::Blue) 'cleanup.jpg'
E 'Event 1.3.png' 'PASKO' 'Paskuhan sa Iriga: Christmas Tree Lighting' 'Salubungin ang Pasko kasama ang buong lungsod.' 'Iriga City Plaza' 'E794' ([PosterTool]::Red) 'paskuhan.jpg'
E 'Event 2.jpg' 'PALAKASAN' "Mayor's Cup Basketball Finals" 'Suportahan ang inyong barangay!' 'Iriga Sports Complex' 'E734' ([PosterTool]::C('8A6A00')) 'basketball.jpg'
E 'Event 3.png' 'KABUHAYAN' 'Livelihood and Job Fair' 'Trabaho at kabuhayan para sa taga-Iriga.' 'Iriga City Hall Grounds' 'E821' ([PosterTool]::BlueFill) 'jobfair.jpg'
