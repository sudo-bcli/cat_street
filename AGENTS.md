# Cat Street — project handoff

Updated for the Godot 4.8 project layout and multi-stop delivery game. Check the working tree and current code before editing.

## Why this game exists

bcli made Cat Street in ten days for Linux Game Jam 2022. It was their first game jam and they consider the 2026 edition their first truly finished game. The original prototype lives at b1d1ef1. Four years later, bcli returned with AI-assisted development, rebuilt the game in Godot 4.7 and published an update on the original itch.io page.

The hook is a mail cat taking a shortcut through the Earth. Start in an American town, fly above the clouds into orbit, or descend through a cavern and emerge upside down in Asia. The absurd geography is intentional. Keep the contrast between the two sides of the planet and the playful humor of the internet cats.

## Start here

- Work from the requested checkout containing project.godot. Multiple local copies exist, so check the path, branch, latest commit and working tree first.
- Use Godot 4.8 at `C:\Users\bclic\scoop\apps\godot\current\godot.exe`. Scoop can change the current version, so check it before testing. Open project.godot and press F5 or run `& $godot --path .` from the repository root with the variable defined below.
- The active scene is `game/Delivery.tscn`. Start with `game/Delivery.gd` for state transitions and physics. See [docs/PLAYTEST.md](docs/PLAYTEST.md) for the module map and playtest checklist.
- Logical resolution is 960 × 540. The current save is `user://postcard.json`. Profile reads the old best score from `user://mail.cfg` on migration and leaves that file intact, including display preferences.
- The developer normally communicates in Chinese. Keep this handoff in English and preserve all six in-game languages.
- The 2022 prototype is available at the `linux-game-jam-2022` tag. Its old scenes and autoload are outside the current game.

## What actually ships

Move with A/D or the arrow keys. Space jumps and can be pressed again in midair. S drops through platforms. In flight use W/S to move vertically. J or Z fires envelopes, and holding the left mouse button aims and fires. P or Esc pauses. M toggles music.

The mail cat starts with five hearts. Players can dodge, shoot or stomp enemies. There are 43 collectible cats across 58 appearances. Preserve the sparse IDs shared by clips, saves and the album. Each world has its own encounter pool, outfit, scenery and music.

| Zone ID | World | Traversal | Spawn interval multiplier |
| --- | --- | --- | --- |
| 0 | Street | American town, awning platforms | 1.00 |
| 1 | Sky | Free flight among clouds | 0.90 |
| 2 | Orbit | Free flight above the planet | 0.82 |
| 3 | Cavern | Underground platforms and headlamp | 0.90 |
| 4 | Asia | Inverted ground and scenery | 0.82 |

- Physical order from bottom to top is Asia → Cavern → Street → Sky → Orbit. Use Route.WORLD_ORDER for adjacency. Delivery.ORDER points to that same array. Numeric IDs follow a different sequence.
- Each defeat earns one power. Defeating an enemy while standing on a qualifying platform earns a second point. The first portal requires 12 power. Each successful crossing adds 2 to the next quota, capped at 18.
- Jump or fly into a charged portal. Missing one preserves power. Arrival resets local charge. Street retains the baseline spawn interval. The other layers spawn enemies more frequently, on top of the shared stage progression.
- Three offers cover two, three or five crossings. The long route turns back after a pickup. Orbit starts with its own handoff. Deliver to the red mailbox, then use Enter on results. Space never dismisses a result.
- Mode and menu page are separate. Physics pauses during crossings while scenery, menus and the music blend keep updating.

## Artwork and sound

- `assets/backdrops/<world>/layers.json` supplies each of five parallax stacks. Asia is painted upside down. Transform drawing and mouse input together while keeping physics upright.
- StreetTown.png is the Street postcard. Above.png supplies Sky and Orbit previews. Below.png supplies Cavern, Asia and the rock bed. Preserve the explicit Street override.
- `assets/cats/` holds numbered atlases, attack and defeat sounds, and Posters.png. Do not renumber files when changing pools in `game/cats/Roster.gd`.
- See MUSIC.md for sources. Retain the Alex-Productions credit and both OFL files from `assets/fonts/` in public builds. GameAudio selects Midnight Cruiser, Once More, orbit.wav, Ancient Caverns and Festival in zone ID order.
- `node tools/score.cjs` writes experiments to `build/score/`. A previous regeneration changed orbit.wav. Preserve the shipped recordings and the standalone `tools/source_audio/huh.wav` sample.

## Verification

Run `python tools/test.py` from the root to check Godot 4.8, import and run every suite including all 18 routes. For a focused run on a fresh checkout, use the commands below.

```powershell
$godot = 'C:\Users\bclic\scoop\apps\godot\current\godot.exe'
& $godot --version
& $godot --headless --import
& $godot --headless --script res://tests/TestDelivery.gd
```

Check for assertion failures and script errors. Also play a visible session to check the HUD, music transitions, portal alignment and inverted controls. Check the browser build separately after export. Keep tests under `tests/` and build outputs under `build/`. The export presets exclude both, along with docs and tools.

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
- Use `python tools/release.py --preview-web` for a local browser build of the working tree. Keep the Web texture overrides in the temporary export copy so desktop and editor imports stay intact.
- Run `python tools/release.py` on Windows to test and package committed HEAD in build/. Use `--publish` only for an authorized release. It uploads the four platform ZIPs to bcli/cat-street via Butler using the short Git commit as the version. Butler is installed in %LOCALAPPDATA%/CatStreetTools/butler. Keep credentials outside the repository.
- Use Godot 4.8 templates. The script generates presets in a temporary Git archive and uses GL Compatibility. The mac channel uses a universal ad-hoc signed ZIP without Apple notarization. Check Butler processing, browser play, download visibility and changelog on itch.io after publishing.
- The 2026 release was built from a clean Git archive using Godot 4.7.2 release templates, GL Compatibility and custom export presets. The checked-in Godot 4 presets cover Web, Windows and Linux. The release script generates four presets in a temporary archive using their shared exclusion filter. The previous local packaging script was work/package.ps1 in the Codex session workspace, outside this repository.
- Web used the single-threaded Web template with index.html at the ZIP root. Windows and Linux x86_64 builds shipped with their matching PCK, MUSIC.md and LICENSE. Verify the exported game loads its assets before uploading.
- On 2026-12-19, Butler processed Calm View build a10d231 for Windows, Linux, macOS and Web. The live browser title screen, changelog and download list were verified. Linux and macOS still need native playtesting.
- No new feature is scheduled. Start the next session by checking git status, the latest commit and the developer's current request.
