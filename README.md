# Metroid: Rumble Mission

A small patch that adds **rumble** to *Metroid: Zero Mission* (GBA, USA), for flashcarts with a built-in motor such as the EZ-Flash Omega Definitive Edition.

## [⬇ Download the patch (v1.1)](https://github.com/mikermak/rumble-mission/releases/download/v1.1/Metroid-Rumble-Mission-v1.1.zip)

Patch only, bring your own ROM. See [how to patch](#how-to-patch).

[![Demo: a Game Boy Advance turns around and shows the motor in the cart rumbling while Kraid explodes](screenshots/demo.gif)](https://youtu.be/k9xbfiBYqrA)

*3D render + emulator footage. The shaking follows the real motor signal.* **[Watch the full video on YouTube](https://youtu.be/k9xbfiBYqrA)** (30 seconds, with sound)

![Title screen](screenshots/1-title.png) ![Deorem](screenshots/2-deorem.png)
![Kraid](screenshots/3-kraid.png) ![Mother Brain](screenshots/4-mother-brain.png)

The game itself is unchanged: same rooms, same physics, same difficulty. You just feel it now. The title screen has been updated accordingly.

## What rumbles

| Moment | What you feel |
|---|---|
| Normal shots | a very short tick |
| Missiles / Super Missiles | a tick when fired, a thump on impact (much heavier for supers) |
| Bombs / Power Bombs | a short thump / a long blast that fades out over almost 3 seconds |
| Screw Attack | a punch for every enemy you jump through |
| Getting hit / dying | a short hit / a hit that fades out |
| Speed Booster, Shinespark | a short rumble, and a bang when you crash into a wall |
| Earthquakes and screen shake | rumbles for as long as the screen shakes |
| Bosses | build-up, quakes during the fight and a heavy finish |
| Escape sequences | a hit for every explosion |
| Cutscenes | follows what happens on screen |

The motor stays off in the pause menu, on the map, in menus, on the title screen, in the attract demos and during room transitions. It is never on for more than 1.5 seconds without a break.

The motor can only be on or off, so lighter rumble is made with short pulses.

## How to patch

You need your own copy of the USA version. **No ROM is included, please don't ask for one.**

1. Open [Rom Patcher JS](https://www.marcrobledo.com/RomPatcher.js/) or Flips.
2. Pick your ROM and one of the `.bps` files from the zip.
3. Apply it and copy the result to your flashcart. On the EZ-Flash, start it with **Clean boot**.

| Patch | Use it for |
|---|---|
| `Metroid - Rumble Mission v1.1.bps` | **Start here.** Tested on a real EZ-Flash Omega DE |
| `Metroid - Rumble Mission v1.1 (Drill Dozer ID).bps` | Same game, but it identifies itself as Drill Dozer. For emulators that only switch on rumble for known rumble games, such as mGBA |

Base ROM: `Metroid - Zero Mission (USA).gba`

```
CRC32  5C61A844
MD5    ebbce58109988b6da61ebb06c7a432d5
SHA-1  5de8536afe1f0078ee6fe1089f890e8c7aa0a6e8
```

Saves from the original game work. Give the save file the same name as the patched ROM.

## Tested

- **EZ-Flash Omega DE:** played on real hardware with the main patch.
- **Emulator:** all weapons, bosses, cutscenes and saving were tested automatically against the original game. With the same input, Samus does exactly the same thing in both. Boss deaths were triggered by a script.
- **Not tested:** other carts, a real controller with mGBA, the Fusion link and combining it with other hacks. Any cart with a motor on the standard GPIO pin (like Drill Dozer) should work. Let me know if you try one!

## Source

Everything is in [`src`](src). The timings and strengths are in one table at the top of `rumble.s`, so they are easy to change. The comments are in Dutch. To build it yourself (needs `arm-none-eabi` binutils):

```
python3 bouw.py "Metroid - Zero Mission (USA).gba" output
```

## Credits

- Idea, direction and hardware testing: mikermak from [Retroid](https://retroid.nl), a small Game Boy modding shop in the Netherlands ([Instagram](https://www.instagram.com/_retroid_/))
- Code and title letters: written with Claude, Anthropic's AI assistant
- Thanks to the [Zero Mission decompilation](https://github.com/metroidret/mzm), [mGBA](https://mgba.io) and the open source [Omega DE kernel](https://github.com/ez-flash/omega-de-kernel)

This is an unofficial fan project, not affiliated with or endorsed by Nintendo. Metroid is a trademark of Nintendo.
