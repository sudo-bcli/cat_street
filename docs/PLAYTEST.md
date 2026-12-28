# Cat Street delivery guide

Open project.godot with Godot 4.8 and press F5. The main scene is [game/Delivery.tscn](../game/Delivery.tscn). Progress is local to the device or browser. No account is required.

## Play

Press Space to open the mail counter. Pick one of three cards with 1, 2, 3, the arrow keys and Space, or the mouse. The game chooses endpoints from valid routes in the five connected worlds. The route shown on the card is the itinerary you will play.

| Card | Crossings | Pattern | Possible routes |
| --- | --- | --- | --- |
| Easy | 2 | Direct | 6 |
| Hard | 3 | Direct | 4 |
| Challenge | 5 | Collect at Asia or Orbit and turn back | 8 |

When starting in Orbit, fly right toward the winged envelope. The handoff completes as the envelope flies to the courier. Combat, meteor showers and the delivery timer start after this pickup. This opening is separate from the turnaround on a five-crossing order.

Each valid crossing advances one stop. Following a different portal leaves the next stop outstanding. The gold destination stays fixed. The progress counter and arrow show the next stop, including the return from a detour. Passing through the final world early does not open its mailbox. After the last crossing, dodge the arrival wave and touch the red mailbox. A missed mailbox returns. At the destination further kills cannot accidentally open an exit.

A successful delivery offers a new choice of three routes with fresh starting points. Hearts, score, distance and difficulty carry over. Press Enter on the result card to continue after delivery or retry after defeat. Extra Space presses from jumping leave the card open. Retry repeats the same itinerary with five hearts and a fresh score. Reselect draws a new set.

- Move with A/D or left/right. Press Space twice to double jump. Drop with S or down. Use W/S or up/down in flight. J or Z fires envelopes. Hold the left mouse button to aim and shoot.
- P or Escape pauses. M toggles music. Open Volume from the title screen or the pause menu. Drag the master, music or effects sliders, or use the arrow keys for 5% steps and Shift for 1% steps. A volume of zero silences the channel. Language, audio, controls, the album, stamps and export are accessible in the pause menu.
- Defeat a cat to gain one charge, or two while on a qualifying platform. The first portal needs 12 power. Each crossing increases the quota by two, up to 18. Missing a gate preserves the charge. Each crossing restores one heart up to five.
- The score multiplier caps at five. A four-second combo timer tracks consecutive defeats separately. At 3, 5, 8 and 12 hits the rewards are trails, faster shots, double shots and a five-second fever. Damage or timeout ends the chain. Crossing and pause freeze timers.
- The first cat arrives alone. Pairs split across platforms and the ground or take different flight paths. After two crossings, trios join the rotation. Enemies stagger their attacks and up to five can be active. A fast clear brings the next wave forward.
- A warning shows the path of an incoming meteor in Orbit. Three envelopes destroy it for one charge. Meteors grant no cat kills. A shower contains three staggered targets.
- The album tracks the 43 review IDs in [the naming audit](CAT_NAMES.md). Only player defeats unlock a cat. A fatal hit identifies its source on the result postcard. The attacker can repeat its attack with sound there. Album playback runs once, then returns to silent idle. Live defeat effects have separate audio. The stamp book tracks ten achievements. The two arrival stamps require crossing a gate into the world.

## Local progress

The first launch reads the previous score from user://mail.cfg and leaves it intact. Godot FileAccess stores progress in user://postcard.json. A previous good file and a separate pre-import snapshot support recovery. The JSON format includes a version, timestamp, scores, distance, deliveries, per-cat KO and fatal-hit counts, stamp IDs, language and playback settings. Version 2 stores all three volume levels and reads version 1 saves with 100% channel gains while retaining mute settings. Active runs are not serialized.

Choose Save on the title screen to transfer a JSON file. Export also works during pause. Import checks size, version, fields, IDs and numeric ranges. Review the summary before choosing to replace the current file. Importing the same backup again does not add progress. On Web the browser handles download and file selection locally. Storage depends on the browser profile and site. Export before clearing site data, changing device or moving to a different host. Avoid running two active games in different tabs of the same site since they share a save.

Auto uses the first supported browser preference or the operating system language. The fallback is English. A manual choice persists across launches. The supported languages are Chinese, English, Japanese, Korean, Russian and Spanish. The display fonts are custom-named weight 800 subsets of [Noto Sans SC](https://github.com/google/fonts/tree/main/ofl/notosanssc) and [Noto Sans KR](https://github.com/google/fonts/tree/main/ofl/notosanskr). The OFL files are in [assets/fonts](../assets/fonts). Regenerate the subsets for new glyphs.

## Project layout

The scene controller in [Delivery.gd](../game/Delivery.gd) coordinates orders, input, movement and combat. Its physics loop advances timers and moves the courier before checking a gate, pickup or delivery. Those events can end the current frame before combat starts.

| Folder | Responsibility |
| --- | --- |
| [game/orders](../game/orders) | Route generates offers and tracks the next required stop, pickups and mailbox. |
| [game/world](../game/world) | Terrain owns ledges and meteors. Portals places exits. Scenery, Depth and CatParallax draw the world and transitions. |
| [game/combat](../game/combat) | Waves schedules formations. Attacks controls warnings, movement and projectiles. |
| [game/cats](../game/cats) | Roster maps stable IDs to pools and localized names. ClipData holds frame timings. CatClips loads the images and sounds. |
| [game/rendering](../game/rendering) | Playfield draws costumes, combat and effects on the shared canvas. |
| [game/ui](../game/ui) | Postcard supplies shared navigation and text. Front draws the title and HUD. Desk handles menu actions and results. Words holds translations. |
| [game/audio](../game/audio) | GameAudio plays clips and crossfades music. Mixer manages audio buses and controls. |
| [game/save](../game/save) | Profile validates and migrates local progress, handles backup recovery and transfers saves. |

The active media are in [assets](../assets). Keep their Godot import settings and UIDs when moving files. Each world has one `layers.json` under `assets/backdrops/`. CatClips builds paths from sparse IDs under `assets/cats/`. A filename search alone will miss these resources. Only the current and adjacent backdrop are needed during a crossing. Atlas pages stay alive through the last draw command of each frame.

## Regression checks

Use `python tools/test.py` from the project root. It checks Godot 4.8, imports resources and runs every `tests/Test*.gd` script. Set the `GODOT` environment variable to override automatic detection. The release script uses the same runner on a clean archive. Scene tests create disposable profiles through [GameTest.gd](../tests/GameTest.gd) before the scene enters the tree.

To run an individual check, import once and select a script. For example, these check dynamic assets, gameplay and all routes.

```powershell
godot --headless --import
godot --headless --script res://tests/TestAssets.gd
godot --headless --script res://tests/TestDelivery.gd
godot --headless --script res://tests/TestFlight.gd -- --all-routes
```

TestFlight drives real movement, combat, gate contacts and mailbox collection. Its automated aim is deliberately precise, so runs do not predict human difficulty. TestShift stages gate contacts for detours, both pickups, carry-over, failure and retries. TestStamps exercises thresholds and duplicate awards. Other suites cover migration, backups, maps, attacks, collisions, terrain, progression and all 58 cat appearances.

## Packaging

Use `python tools/release.py --preview-web` to test local changes and build `build/web-preview-*/cat-street-web.zip` without publishing. Serve the adjacent `web/` directory over HTTP to play. The preview and committed Web releases use the same temporary Godot project. Its texture imports use lossy compression for scenery, sprite sheets and cat animations, with higher quality for the molten core. Resolution, audio, UI, the editor presets and desktop assets stay unchanged. The editor's Web Playtest preset uses the original imports.

Compare the size of `index.pck` when tuning the first load. The browser fetches it and `index.wasm` before gameplay. ZIP size measures the upload, and HTTP compression and caching affect the bytes players actually download.

The project includes presets for single-threaded Web, Windows x86-64 and Linux x86-64 with the compatibility renderer. On Windows, run `python tools/release.py` to test and package the committed revision for all three platforms and universal macOS. Add `--web-only` to build just the browser version. This also limits `--publish` to the Web channel. The release version is the short Git commit ID. Use the matching [official 4.8 templates](https://github.com/godotengine/godot-builds/releases/tag/4.8-stable). Web needs an HTTP server with a WebAssembly MIME type. Keep index.html at the archive root. Retain LICENSE, [music credits](../MUSIC.md) and both font licenses. In Asia, listen for Dakaimen’s “真棒！” just after the double tap. Other attack calls should not interrupt the phrase. Check the same cue in the album and on the result postcard. Before release, check media permissions, Linux playback and browser saves in an actual itch.io embed.
