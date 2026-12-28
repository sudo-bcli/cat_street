# Cat Street

English · [简体中文](README.zh-CN.md) · [Play on itch.io](https://bcli.itch.io/cat-street)

A mail cat sets out from an American town and takes a shortcut through the Earth. In this side-scrolling adventure, you can climb from the street through the clouds into orbit, or head down through a cavern and come out upside down in Asia.

![The mail cat fires an envelope on a sunset street lined with striped awnings](docs/screenshots/street.png)

## How to play

Choose an order with **1**, **2** or **3** at the mail counter. Routes take two, three or five crossings. Follow the arrow to the next stop and deliver the letter to the red mailbox at the final destination. A five-crossing route includes a pickup and a return trip. In Orbit, collect your starting letter by flying right.

Defeat 43 different cats to complete the album and earn ten stamps by completing challenges. Open the pause menu to replay attacks, adjust the volume, switch between six languages or export a save. Import a backup from the title screen. See the [delivery guide](docs/PLAYTEST.md) for routes, saves and testing.

Fire envelopes or stomp enemy cats to charge a portal. The first portal takes 12 power. A defeat normally earns one point, but taking down an enemy while standing on a platform earns two. Jump or fly into a charged portal to reach the next layer. If you miss it, you keep your charge.

| Action | Control |
| --- | --- |
| Move left or right | A / D or ← / → |
| Jump or double-jump | Press Space, then press it again in midair |
| Drop through a platform | S or ↓ |
| Ascend or descend in flight | W / S or ↑ / ↓ |
| Fire envelopes | Hold J or Z, or hold the left mouse button to aim and fire |
| Pause or resume | P or Esc |
| Toggle music | M |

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

## Jam origins and credits

bcli made the original Godot 3 prototype in ten days for [Linux Game Jam 2022](https://itch.io/jam/linux-game-jam-2022). Browse the original source at the [linux-game-jam-2022 tag](https://github.com/sudo-bcli/cat_street/tree/linux-game-jam-2022).

[Music credits](MUSIC.md) · [GNU GPL v3 license](LICENSE)
