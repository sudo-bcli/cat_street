# Cat Street — project handoff

Reviewed on 2026-12-23 against main at 0b99659 and the new project website. Check the working tree and current code before editing.

## Why this game exists

bcli made Cat Street in ten days for Linux Game Jam 2022. It was their first game jam and they consider the 2026 edition their first truly finished game. The original prototype lives at b1d1ef1. Four years later, bcli returned with AI-assisted development, rebuilt the game in Godot 4.7 and published an update on the original itch.io page.

The hook is a mail cat taking a shortcut through the Earth. Start in an American town, fly above the clouds into orbit, or descend through a cavern and emerge upside down in Asia. The absurd geography is intentional. Keep the contrast between the two sides of the planet and the playful humor of the internet cats.

## Start here

- Active checkout on the developer's PC is D:/bcli/Workspace/Game/cat_street.
- Use Godot 4.8 at `C:\Users\bclic\scoop\apps\godot\current\godot.exe`. Scoop can change the current version, so check it before testing. Open project.godot and press F5 or run `& $godot --path .` from the repository root with the variable defined below.
- The active scene is Delivery.tscn. Asset/Delivery.gd owns the game loop, state, input, rendering, enemy patterns, audio, progression and HUD. Asset/Depth.gd draws the underground journey and depth effects. Main.tscn and the older scene hierarchy belong to the earlier implementation.
- Logical resolution is 960 × 540. Keep both run/best and display/calm_view when saving user://mail.cfg.

## Calm View

Press B at any time to toggle Calm and Classic. The title, pause and game-over screens show the current view. Calm defaults to on to help players track enemies and projectiles against detailed scenery.

In Asset/Delivery.gd, Calm fixes horizontal panorama movement, hides scrolling Sky clouds and applies BACKDROP_TINT behind platforms and combat sprites. On turns, camera_anchor moves toward the new look-ahead position at 180 logical pixels per second. Classic restores the original parallax, colors and camera response. Both modes retain vertical journeys between worlds.
- The developer normally communicates in Chinese. Keep public game copy and this handoff in English.

## What actually ships

Move with A/D or the arrow keys. Space jumps and can be pressed again in midair. S drops through platforms. In flight use W/S to move vertically. J or Z fires envelopes, and holding the left mouse button aims and fires. P or Esc pauses. M toggles music.

The mail cat starts with five hearts. Players can dodge, shoot or stomp enemies. There are 13 enemy types with distinct attack patterns and sounds. Each world has its own encounter pool, outfit, scenery and music.

| Zone ID | World | Traversal | Spawn interval multiplier |
| --- | --- | --- | --- |
| 0 | Street | American town, awning platforms | 1.00 |
| 1 | Sky | Free flight among clouds | 0.90 |
| 2 | Orbit | Free flight above the planet | 0.82 |
| 3 | Cavern | Underground platforms and headlamp | 0.90 |
| 4 | Asia | Inverted ground and scenery | 0.82 |

- Physical order from bottom to top is Asia → Cavern → Street → Sky → Orbit. Use ORDER in Delivery.gd for adjacency. Numeric IDs follow a different sequence.
- Each defeat earns one power. Defeating an enemy while standing on a qualifying platform earns a second point. The first portal requires 12 power. Each successful crossing adds 2 to the next quota, capped at 18.
- Jump or fly into a charged portal. Missing one preserves power. Arrival resets local charge. Street retains the baseline spawn interval. The other layers spawn enemies more frequently, on top of the shared stage progression.
- Q/E travel, R weapon cycling and the 3/5-kill unlock system appeared in an earlier experiment. The released build uses portals and envelopes. Timed deliveries and parcel missions were brainstorming ideas only.

## Artwork and sound

Street uses Asset/StreetTown.png, a standalone American sunset panorama. The first panel of Above.png still contains the older Japanese street. Preserve the explicit Street override when changing the atlas loader. Sky and Orbit use Above.png. The underground and inverted environments use Below.png. Panoramas alternate mirrored tiles, so visible lettering will reverse.

See MUSIC.md for track sources and attribution. Keep the Alex-Productions attribution with public builds. Delivery.gd selects Midnight Cruiser, Once More, orbit.wav, Ancient Caverns and Festival in zone ID order. tools/score.cjs synthesizes music and effects and writes WAV files directly into Asset/Audio. Run it in a scratch copy when experimenting. A previous regeneration reproduced 14 effects exactly but orbit.wav differed. Preserve the shipped recordings and the separate huh.wav sample.

## Verification

Run these commands from the project root, in order, on a fresh checkout.

```powershell
$godot = 'C:\Users\bclic\scoop\apps\godot\current\godot.exe'
& $godot --version
& $godot --headless --import
& $godot --headless --script res://TestDelivery.gd
```

Check the output for assertion failures and script errors. The regression suite exercises generated maps, portal routes, missed gates, movement, damage, attacks, costumes and audio. Also play a visible session to check the HUD, music transitions, portal alignment and inverted controls. Check the browser build separately after export.

Compare both views during repeated turns on Street and flight in Sky. Check that platforms remain bright, then restart to verify the view preference and best score persist together.

## Project website

- GitHub Pages serves https://sudo-bcli.github.io/cat_street/ from the main branch, /docs folder. Changes pushed there update the public guide independently of itch.io game releases. The personal homepage is a separate repository.
- Edit docs/index.html, docs/style.css and docs/site.js directly. No build step is required. Keep Chinese and English copy in sync, including the controls and gallery captions in site.js. Use relative asset paths to preserve the /cat_street/ prefix.
- docs/courier.png comes from the in-game mail cat sprite. Keep docs/screenshots/street.png at its original path because both READMEs use it. The four WebP screenshots show the other worlds in Classic view.
- Preview with `python -m http.server 8765 --bind 127.0.0.1 --directory docs` and open http://127.0.0.1:8765/. After deployment, verify the public subpath, all five images, language persistence, mobile layout, FAQ and links to itch.io, source and home.

## itch.io analytics

- Run `powershell.exe -NoProfile -File .\tools\itch-stats.ps1` from the repository root under the developer's Windows account with access to the real LocalAppData folder. On 2026-12-19, Windows PowerShell 5.1 successfully reused the saved key and retrieved views and downloads without a browser.
- The script selects project 1509536 from `GET https://api.itch.io/profile/games` and appends a UTC snapshot to `%LOCALAPPDATA%\CatStreetTools\stats\1509536.csv`. Changes cover the interval since the previous run. Totals include the 2022 Jam release and can include repeat activity.
- The verified API response omitted browser plays. Treat missing values as unknown. Use [project analytics](https://itch.io/game/summary/1509536) for browser plays, referrers and per-file downloads.
- Only for first use or key rotation, append `-Setup` to the command. Enter a personal web key from https://itch.io/api-keys at the masked prompt. The Butler wharf key lacks `profile:games` access. Windows DPAPI protects the saved key. Keep credentials and analytics history out of Git and never paste keys into chat.

## Release history and next-session notes

- Source and history live at https://github.com/sudo-bcli/cat_street on main. The 2026 update was pushed as e2eafee. See LICENSE for GPLv3 and MUSIC.md for separate music credits.
- Existing public page is https://bcli.itch.io/cat-street. Preserve the original 2022 Jam downloads and history. The developer prefers organic discovery.
- Run `python tools/release.py` on Windows to test and package committed HEAD in build/. Use `--publish` only for an authorized release. It uploads the four platform ZIPs to bcli/cat-street via Butler using the short Git commit as the version. Butler is installed in %LOCALAPPDATA%/CatStreetTools/butler. Keep credentials outside the repository.
- Use Godot 4.8 templates. The script generates presets in a temporary Git archive and uses GL Compatibility. The mac channel uses a universal ad-hoc signed ZIP without Apple notarization. Check Butler processing, browser play, download visibility and changelog on itch.io after publishing.
- The 2026 release was built from a clean Git archive using Godot 4.7.2 release templates, GL Compatibility and custom export presets. The checked-in export_presets.cfg still lists Godot 3 targets such as HTML5 and Linux/X11. Recreate Godot 4 presets before a new export. The previous local packaging script was work/package.ps1 in the Codex session workspace, outside this repository.
- Web used the single-threaded Web template with index.html at the ZIP root. Windows and Linux x86_64 builds shipped with their matching PCK, MUSIC.md and LICENSE. Verify the exported game loads its assets before uploading.
- On 2026-12-19, Butler processed Calm View build a10d231 for Windows, Linux, macOS and Web. The live browser title screen, changelog and download list were verified. Linux and macOS still need native playtesting.
- No new feature is scheduled. Start the next session by checking git status, the latest commit and the developer's current request.
