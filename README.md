# Cat Street v1.0.0 — The Final Delivery

English · [简体中文](README.zh-CN.md) · [Play on itch.io](https://bcli.itch.io/cat-street) · [Game guide](https://sudo-bcli.github.io/cat_street/) · [v1.0.0 release](https://github.com/sudo-bcli/cat_street/releases/tag/v1.0.0)

You’re a mail cat with a letter to deliver and a funny idea of what counts as a shortcut. Double-jump across the awnings of a small American town, fly through the clouds into orbit, or dive through the center of the Earth and pop out upside down in Asia.

Pick a route, follow the arrow and get your letter to the red mailbox. How many letters can you deliver in one shift?

![The mail cat fires an envelope on a sunset street lined with striped awnings](docs/screenshots/street.png)

Select **Run game** on itch.io to play with a keyboard in your browser, or [download v1.0.0 for Windows, Linux or macOS](https://bcli.itch.io/cat-street#download). The experimental Mac app supports Intel and Apple silicon. Gatekeeper may block it because it isn’t notarized.

## How to play

Press **Space** on the title screen to choose from three orders. There are **18 routes** across five connected worlds. Street, Sky, Orbit, Cavern and Asia each have their own scenery, music and mail cat outfit.

| Order | Portal crossings | Route |
| --- | --- | --- |
| 1 · Easy | 2 | A short delivery in one direction |
| 2 · Hard | 3 | A longer delivery in one direction |
| 3 · Challenge | 5 | Pick up mail in Orbit or Asia, then turn back |

1. **Set out with five hearts.** If your route starts in Orbit, fly right to catch the winged envelope. Shoot down meteors for extra power.
2. **Charge a portal.** Dodge attacks, stomp on cats or fire envelopes. Each cat you defeat gives you one point of power, or two if you’re standing on a platform. Your first portal needs 12 points.
3. **Follow the arrow.** Jump or fly into a charged portal. Missed it? Keep going. Your charge carries over. Each crossing restores one heart, up to five, and raises the next target by two points, up to 18.
4. **Touch the red mailbox** after visiting every stop in order. If you miss it, another one will appear.

On the results screen, press **Enter** to take another order with your score and remaining hearts. After a defeat, **Enter** retries the same route with five hearts and a fresh score. Space leaves the results on screen.

## Cats, combos and stamps

- **43 cats.** Spot a few familiar faces from the internet. Defeat a cat to unlock its entry in **Cats**, where you can replay its attack with sound.
- **Combos.** Defeat cats in quick succession to raise your score multiplier. At 5 hits you fire faster, at 8 you shoot two envelopes at once, and at 12 you get five seconds of rapid fire. Taking damage or going four seconds without a defeat breaks the combo.
- **10 stamps.** Open **Stamps** to see the challenges that unlock each stamp.

## Controls

| Key | Action |
| --- | --- |
| `Space` | Start the game or confirm a menu choice |
| `1` / `2` / `3` | Accept Easy, Hard or Challenge |
| `A` / `D` or `←` / `→` | Move left or right |
| `Space` / `W` / `↑` / `Enter` | Jump, then press again to double-jump |
| `S` / `↓` | Drop through a platform |
| `W` / `S` or `↑` / `↓` | Fly up or down in Sky and Orbit |
| `J` / `Z` | Hold to fire envelopes |
| Left mouse button | Hold to aim and fire |
| `P` / `Esc` | Pause or resume |
| `M` | Toggle music |
| Arrow keys / `WASD` / `Tab` | Navigate menus |
| `Enter` | Confirm, continue after delivery or retry after defeat |
| `Esc` | Go back in menus |

## Languages and saves

From the title screen or pause menu, adjust the volume or open **Language** to choose English, Simplified Chinese, Japanese, Korean, Russian or Spanish.

Records, cats and stamps are saved automatically on your device or in your browser. To move between browser and desktop, choose **Save → Export** on the title screen or while paused, then **Save → Import** on the other version’s title screen. Export before clearing browser data. Backups can’t resume an unfinished delivery.

## Run from source

Open [project.godot](project.godot) in Godot 4.8 and press F5 to run the game. The main scene is [game/Delivery.tscn](game/Delivery.tscn).

Start with `_physics_process` in [game/Delivery.gd](game/Delivery.gd) for frame order or `begin_order` for the start of a delivery.

| Change | Where to look |
| --- | --- |
| Routes, pickups and mailboxes | [game/orders](game/orders) |
| Terrain, portals, crossings and parallax | [game/world](game/world) |
| Waves, attacks, cat IDs and animation | [game/combat](game/combat), [game/cats](game/cats) |
| Character drawing, menus and translations | [game/rendering](game/rendering), [game/ui](game/ui) |
| Volume, music transitions and saves | [game/audio](game/audio), [game/save](game/save) |
| Images, recordings, fonts and licenses | [assets](assets), [music credits](MUSIC.md) |

Run `python tools/test.py` from the project root to import assets and run all [regression tests](tests), including all 18 routes. Set `GODOT` to the Godot 4.8 executable path if needed.

Run `python tools/release.py --preview-web` to test the working tree and [build a smaller Web ZIP](docs/PLAYTEST.md#packaging) locally.

See the [delivery and testing guide](docs/PLAYTEST.md) for route rules, save files and individual test commands.

## Jam origins and credits

bcli built the original Godot 3 prototype in ten days for [Linux Game Jam 2022](https://itch.io/jam/linux-game-jam-2022), their first jam. Four years later, they came back to finish Cat Street. The `2022_jam` downloads on itch.io are the original prototype. Its source is preserved at the [linux-game-jam-2022 tag](https://github.com/sudo-bcli/cat_street/tree/linux-game-jam-2022).

The music in Asia is [Upbeat Chinese New Year](https://www.free-stock-music.com/alex-productions-upbeat-chinese-new-year.html) by [Alex-Productions](https://onsound.eu/) via Free Stock Music, licensed under [CC BY 3.0](https://creativecommons.org/licenses/by/3.0/deed.en_US).

[Music credits](MUSIC.md) · [GNU GPL v3 license](LICENSE)
