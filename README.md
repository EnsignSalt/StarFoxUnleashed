# Star Fox Unleashed

**By Ensign Salt** · [ensignsalt@gmail.com](mailto:ensignsalt@gmail.com) · [YouTube (@EnsignSalt)](https://www.youtube.com/@EnsignSalt)

*The classic SNES Star Fox, now with silky smooth gameplay and animations!*

---

## Overview

The original *Star Fox* was limited by the hardware of the time to a max of 20fps, but often crawled at single-digit framerates. Since gameplay was designed around the framerate, efforts to overclock the SNES and Super FX chip resulted in 20fps gameplay that was too fast, and a subpar experience.

**Star Fox Unleashed gives you both speed and great gameplay. Even on real hardware**

The framerate cap has been lifted to a solid 30fps, and game speeds have been modified to account for the increased framerate — approximately double the original on average. An optional patch is also available for the "hypothetical" Super FX 3 chip made for the new SNES DOOM project, including FastROM for increased CPU performance.

**Works on real hardware and/or flash carts!**


### Improvements made
1. Removed the three-IRQ render path, reducing it to two, similar to the PAL release. Coupled with tweaks to blanking intervals, this can boost the framerate maximum to 30fps.
2. Strats (game strategies) are now run 30 times a second, regardless of framerate. Dropped frames do not slow game cadence.
3. Bumping to 30fps on an overclocked Super FX effectively doubles game speeds. Velocities and animation timings were halved to match. Effective gameplay speed in Star Fox Unleashed is within about 10% of the original.
4. Object animations were "tweened" to provide double the motion
5. Numerous CPU and SFX optimizations were employed to squeeze out performance wherever possible.


This is a refined preview, approaching a polished release.

> **Important:** To play this release, you **REALLY SHOULD** run with an overclocked Super FX chip. Without it, the game won't play much differently. While many efforts were made to optimize performance, overclocking the SNES CPU in your emulator (if possible) will eliminate some remaining areas of CPU-bound slowdown.

### Goals of This Hack

1. Play *Star Fox*.
2. Increase the framerate of gameplay and game objects.
3. Learn things and have fun.

---

## Instructions

1. Patch `Star Fox (USA) (Rev 2).sfc` or `Star Fox (Japan) (Rev 1).sfc` with the appropriate `.bps` file from the Releases area.
2. Overclock your SNES CPU and Super FX chip in your emulator or flash cart as far as you can.
3. Refer to the [Emulation and Flash Cart Examples](#emulation-and-flash-cart-examples) section below for settings known to work well.

---

## Known Issues as of Preview 5

1. Title screen flicker on base ROM on real hardware. FX3 build is fine.
2. Difficulty levels 2 and 3 have not been fully playtested.
3. Perfection is subjective.

---

## FAQ

### Does this work on real hardware?

Yes! Tested on a FX Pak Pro. Use the FX3 build for best performance. For even better performance, use an emulator. But I know that's not your style.

### Why 30fps and not 60fps?

Due to how the Super FX and SNES CPU talk, it's not possible for Star Fox to go higher than 30fps on real hardware in-game. And since so much of *Star Fox*'s logic is based on counting frames and not tied to time itself, increasing the framerate increases game speeds. Retiming is complicated and certain game sequences don't take kindly to it. A rock-solid 30fps provides an experience that's lightyears better, while suppressing the jank that un-retimed assets would demonstrate.

### I don't like this. Star Fox was perfect and this is not.

That's not a question.

### There are already 30fps and 60fps mods for Star Fox...

Did you actually try them? And did you try this one?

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
  - **Additional Scanlines before NMI:** `600`
  - **Additional Scanlines after NMI:** `600`
- **Super FX Clock Speed:** `1000%`

---

## Unknown Issues

You tell me! Send reports to [EnsignSalt@gmail.com](mailto:EnsignSalt@gmail.com) or [GitHub](https://github.com/EnsignSalt/StarFoxUnleashed).


## Credits

- Special thanks to **Kandowontu**, **Sunlit**, and more in the *Star Fox* hacking scene.
- Based on **UltraStarFox**. After an initial discussion with Sunlit in the summer of 2026 at the start of development, Star Fox Unleashed is being presented as a hard fork not meant to be upstreamed. It is a slop-based conversion, far-diverged from UltraStarFox in interesting and confusing ways.