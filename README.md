# GoldMiner-Rebirth

The classic game remake. Build for GameShell, Trimui (Smart Pro and Brick) and other LOVE2D compatible gaming handheld devices. Made with [LÖVE](https://love2d.org/)(11.1).

Download the latest Release [here](https://github.com/zzxzzk115/GoldMiner-Rebirth/releases/latest).

This game is available on the [PortMaster](https://portmaster.games/index.html) platform (Source can be found [here](https://github.com/PortsMaster/PortMaster-New/tree/main/ports/goldminer)). Many thanks to [JanTrueno](https://github.com/JanTrueno)!

## Localization

Open **Language** on the main menu and choose **English** or **简体中文**. Use Up/Down and Enter on a keyboard, or the D-pad and A/B/Start on a controller. **Back**, Escape, or the controller's Select/Back button cancels the selection.

The selection takes effect immediately and is saved in `language.txt` in LÖVE's save directory. High scores stay in `savedata.txt`. On the first run, or if the saved preference is unreadable or unsupported, the game uses `LANG` in `conf.lua` (English by default).

On the 320×240 canvas, Chinese titles use a 16px [Chill Bitmap](https://github.com/Warren2060/ChillBitmap) fallback for Kurland. The HUD uses 10px monospaced [Fusion Pixel](https://github.com/TakWolf/fusion-pixel-font). Shop dialogue and descriptions use its 12px proportional face with 13px line spacing. Menu credits and shop prices use the original fonts.
The bundled Chinese fonts are subsets. When adding Chinese text, check its glyphs in the font for that screen. The upstream licenses are included in `fonts/`.
To add a language, add its ID to `i18n.languages`, supply its native name and strings in `lang.lua`, and provide fonts that cover its script. Multi-line text is wrapped manually with `\n`.

## How to play

| Action                                                       | GameShell, Trimui & others | PC             |
| ------------------------------------------------------------ | -------------------------- | -------------- |
| Exit the game                                                | Menu button                | Escape         |
| Menu Confirm or Buy items                                    | A/B button or Start button | Enter          |
| Throw a dynamite                                             | X/Y button or D-pad Up     | Up             |
| Release the hook                                             | A/B button or D-pad Down   | Down           |
| Exit the current level when you reach the goal or Confirm shopping | Select button              | Space          |
| Select the shop item                                         | D-pad Left and Right       | Left and Right |

## Two-player LAN co-op

Run the same native build on both devices and connect them to the same local network. In **LAN Co-op**, one player selects **Create Room**. The other selects **Find Rooms** and confirms the host's address in the list. The round starts as soon as the second miner joins. If broadcast discovery is blocked, select **Join by IP** and enter the host's local IPv4 address. Discovery uses UDP 38450 and gameplay uses UDP 38451. The host runs the game for both players.

Select **Miner Outfit** before creating or joining a room. Pick a shirt and trouser colour independently with Left/Right. Both devices see the outfit, and the game remembers it locally. The crown marks the host and the star marks your miner.

Each player controls one hook with the usual drop and dynamite buttons. P1 has an amber rope and claw, and P2 has a blue rope and claw. The matching swatch and each player's dynamite stock sit beside their number. The finish-early control appears in the centre of the header. A strength pickup floats up over the miner who collected it. Both players contribute to one cash total and one target. After reaching it, either player can finish early with Space or Select. The host confirms the next level or retries after a loss. Co-op proceeds directly from one mine to the next. Escape or the controller's Start button leaves an active round.

## Screenshots

| Screen | English | 简体中文 |
| --- | --- | --- |
| Main menu | ![Main menu in English](./pictures/screenshots_01_main_menu.png) | ![Main menu in Simplified Chinese](./pictures/main_menu_zh.png) |
| Language selection | ![Language selection in English](./pictures/language_en.png) | ![Language selection in Simplified Chinese](./pictures/language_zh.png) |
| First goal | ![First goal in English](./pictures/screenshots_02_first_goal.png) | ![First goal in Simplified Chinese](./pictures/first_goal_zh.png) |
| Gameplay | ![Gameplay in English](./pictures/screenshots_03_level01.png) | ![Gameplay in Simplified Chinese](./pictures/level01_zh.png) |
| Shop | ![Shop in English](./pictures/screenshots_04_shop.png) | ![Shop in Simplified Chinese](./pictures/shop_zh.png) |

## Photos

### GameShell

![menu](./pictures/photos_01_main_menu.jpg)

![first goal](./pictures/photos_02_first_goal.jpg)

![level01](./pictures/photos_03_level01.jpg)

### Trimui Brick (RED)

![menu](./pictures/photos_04_trimui_brick_red_01.jpg)

![first goal](./pictures/photos_05_trimui_brick_red_02.jpg)

![level01](./pictures/photos_06_trimui_brick_red_03.jpg)

## 3rd

- [hump](https://github.com/vrld/hump) and [lume](https://github.com/rxi/lume) for utility functions.
- [push](https://github.com/Ulydev/push) for resolution-handling.
- [tick](https://github.com/bjornbytes/tick) for a custom tick-rate.

## Release Notes

Checkout release notes [here](./ReleaseNotes.md).

## Project status

Checkout project status [here](https://github.com/zzxzzk115/GoldMiner-Rebirth/projects/1).


## License

This project's codes are licensed under the [MIT](./LICENSE) license.

Origin assets are from Internet, I modified them.
