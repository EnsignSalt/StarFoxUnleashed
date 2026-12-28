# Star Fox Unleashed

**By Ensign Salt** · [ensignsalt@gmail.com](mailto:ensignsalt@gmail.com) · [YouTube (@EnsignSalt)](https://www.youtube.com/@EnsignSalt)

*The classic SNES Star Fox, now with silky smooth gameplay and animations!*

---

## Overview

The original *Star Fox* was limited by the hardware of the time to a max of 20fps, but often crawled at single-digit framerates. Since gameplay was designed around the framerate, efforts to overclock the SNES and Super FX chip resulted in 20fps gameplay that was too fast, and a subpar experience.

**Star Fox Unleashed gives you both speed and great gameplay. Even on real hardware**

The framerate cap has been lifted, and game speeds have been modified to account for the increased framerate — approximately double the original on average. An optional patch is also available for the "hypothetical" Super FX 3 chip made for the new SNES DOOM project, including FastROM for increased CPU performance.
On emulators, the game can run at the full resolution of the SNES at 256x224, at a full 60 frames per second!


**Works on real hardware and/or flash carts!**


### Improvements made
1. Removed the three-IRQ render path, reducing it to two, similar to the PAL release. Coupled with tweaks to blanking intervals, this can boost the framerate maximum to 30fps.
2. Strats (game strategies) are now run 30 times a second, regardless of framerate. Dropped frames do not slow game cadence.
3. Bumping to 30fps on an overclocked Super FX effectively doubles game speeds. Velocities and animation timings were halved to match. Effective gameplay speed in Star Fox Unleashed is within about 10% of the original.
4. Object animations throughout the game have been "tweened" to showcase smoother motion.
5. Overclocked emulators provide enough headroom to run at a full 60fps and expanded 256x224 resolution. Strats are still 30 per second, but motion updates every frame.
6. On non-overclocked hardware, an expanded 256px-wide option is available with a half-vertical resolution that greatly increases framerate.
7. Anamorphic Widescreen is available for use on modern 16:9 displays.
8. Numerous CPU and SFX optimizations were employed to squeeze out performance wherever possible.


> **Important:** To play this release, you **REALLY SHOULD** run with an overclocked Super FX chip. (But you don't have to.) Many efforts were made to optimize performance for any hardware, but overclocking the SNES CPU in your emulator (if possible) will eliminate some remaining areas of CPU-bound slowdown and frameskips, and open up Max mode.

### Goals of This Hack

1. Play *Star Fox*.
2. Increase the framerate of gameplay and game objects.
3. Learn things and have fun.

---

## Instructions

1. Patch `Star Fox (USA) (Rev 2).sfc` or `Star Fox (Japan) (Rev 1).sfc` with the appropriate `.bps` file from the Releases area.
2. Overclock your SNES CPU and Super FX chip in your emulator or flash cart as far as you can. Refer to the [Emulation and Flash Cart Examples](#emulation-and-flash-cart-examples) section below for settings known to work well.
3. Start the game select the proper modes for you. Widescreen ON/OFF, Max mode for overclocked emulators, Half-Max mode for low-end hardware, or vanilla Standard mode.

---

## Known Issues as of 1.0

1. Every 1.0 software is perfect.

---

## FAQ

### Does this work on real hardware?

Yes! Tested on a FX Pak Pro. Use the FX3 build for best performance. There are some drops in framerate on real hardware, but the gameplay speed stays solid. For even better performance, use an emulator. But I know that's not your style.

### Why not 60fps on real hardware?

Due to how the Super FX and SNES CPU talk, it's not possible for Star Fox to go higher than 30fps on real hardware in-game. And since so much of *Star Fox*'s logic is based on counting frames and not tied to time itself, increasing the framerate increases game speeds. Retiming is complicated and certain game sequences don't take kindly to it. A rock-solid 30fps provides an experience that's lightyears better, while suppressing the jank that un-retimed assets would demonstrate.

### I don't like this. Star Fox was perfect and this is not.

That's not a question.

### There are already 30fps and 60fps mods for Star Fox...

Did you actually try them? And did you try this one?

### Yeah but the recomp...

This version has improvements above and beyond the recomp, such as smoother animations. Gameplay and motion feels loads better here, though that's my subjective opinion. Maybe you can decide for yourself?

---

## Emulation and Flash Cart Examples

### FXPAK Pro / sd2snes

- **SuperFX Speed:** `Fast (or, use the FX3 build with sd2snes+)`

### RetroArch — Mesen-S Core

- **Overclock:** `Very High`
- **Overclock Type:** `After NMI`
- **Super FX Clock Speed:** `1000%`

### RetroArch — Snes9X Core

- **SuperFX Overclocking:** `500%`
- **Reduce Slowdown (Unsafe):** `Max`

### MesenCE

- **PPU Vertical Blank Configuration:**
  - **Additional Scanlines before NMI:** `999`
  - **Additional Scanlines after NMI:** `999`
- **Super FX Clock Speed:** `1000%`

---

## Unknown Issues

You tell me! Send reports to [EnsignSalt@gmail.com](mailto:EnsignSalt@gmail.com) or [GitHub](https://github.com/EnsignSalt/StarFoxUnleashed).


## Credits

- Special thanks to **Kandowontu**, **Sunlit**, and more in the *Star Fox* hacking scene.
- Based on **UltraStarFox**. After an initial discussion with Sunlit in the summer of 2026 at the start of development, Star Fox Unleashed is being presented as a hard fork not meant to be upstreamed. It is a slop-based conversion, far-diverged from UltraStarFox in interesting and confusing ways.