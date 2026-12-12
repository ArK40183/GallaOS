# Emulation

This document covers supported cores, standalone arcade emulators, BIOS files,
core installation, and per-core configuration.

## Cores

Libretro cores are in `br2-external/package/emulators/libretro/galla-core-<name>/`, listed in `package/emulators/libretro/galla-cores/Config.in`; shared build macros are in `br2-external/external.mk`.

| System | Extensions | Core | Package |
| --- | --- | --- | --- |
| Neo Geo Pocket (Color) | `.ngp` `.ngc` `.ngpc` `.npc` | `mednafen_ngp_libretro.so` | `galla-core-ngp` |
| NES / Famicom, Famicom Disk System | `.nes` `.unf` `.unif` `.fds` `.qd` | `fceumm_libretro.so` | `galla-core-fceumm` |
| Super Nintendo | `.sfc` `.smc` `.swc` `.fig` | `snes9x_libretro.so` | `galla-core-snes9x` |
| PC Engine / TurboGrafx-16, PC Engine CD | `.pce` `.sgx` `.cue` `.chd` | `mednafen_pce_fast_libretro.so` | `galla-core-pce` |
| Atari 2600 | `.a26` `.bin` | `stella2014_libretro.so` | `galla-core-stella` |
| PICO-8 (FAKE-08) | `.p8` `.png` | `fake08_libretro.so` | `galla-core-fake08` |
| PlayStation | `.cue` `.chd` `.pbp` `.iso` `.m3u` | `pcsx_rearmed_libretro.so` | `galla-core-pcsx-rearmed` |
| Sega Saturn | `.cue` `.chd` `.iso` `.ccd` `.mds` `.bin` `.m3u` `.zip` | `yabause_libretro.so` | `galla-core-yabause` |
| Nintendo 64 | `.z64` `.n64` `.v64` `.zip` | `mupen64plus_next_libretro.so` | `galla-core-mupen64plus-next` |
| Sega Dreamcast | `.gdi` `.cdi` `.chd` `.cue` `.m3u` | `flycast_libretro.so` | `galla-core-flycast` |
| Neo Geo AES / MVS | `.neo` | `geolith_libretro.so` | `galla-core-geolith` |
| Sega / Nintendo Triforce | `.iso` `.gcm` | `dolphin_libretro.so` | `galla-core-dolphin` |
| Game Boy / Color | `.gb` `.gbc` | `gambatte_libretro.so` | `galla-core-gambatte` |
| Game Boy Advance | `.gba` | `mgba_libretro.so` | `galla-core-mgba` |
| Mega Drive, Master System, Game Gear, SG-1000, Sega CD | `.md` `.gen` `.smd` `.bin` `.sms` `.gg` `.sg` `.cue` `.chd` `.iso` | `genesis_plus_gx_libretro.so` | `galla-core-genesis-plus-gx` |
| WonderSwan / Color | `.ws` `.pc2` `.wsc` | `mednafen_wswan_libretro.so` | `galla-core-wswan` |

`board/rg-rotate/runtime-config/cores.conf` is the single map the launcher and `galla-session` read, one system per line:
`system folder name | menu name | tag | core | extensions`. The folder name is what the launcher matches against folders in a path.
To add a system: copy a `galla-core-*` directory, source its `Config.in` from `galla-cores/Config.in`, set `BR2_PACKAGE_GALLA_CORE_<NAME>=y` in `galla_defconfig`, and add a line to `cores.conf`.

The Core choice in the options menu lists every core named in `cores.conf`, whatever the system.
Core source revisions are pinned in each `galla-core-*.mk`; bump the revision there to update a core. Yabause is software-rendered and Saturn performance varies substantially by game and device. PICO-8 cartridges go in `ROMS:/roms/pico8/` (or any folder named `pico8`); FAKE-08 supports `.p8` and cartridge `.png` files. FAKE-08 is a compatibility implementation, not the official PICO-8 runtime.
Nintendo 64 uses Mupen64Plus-Next (GLideN64, GLES3 build, aarch64 dynarec); performance varies by game. The pad has no analog sticks, so for N64 cores the D-pad also drives the left stick; the C buttons default to the right stick and can be remapped in RetroArch's Quick Menu > Controls. Core options are written once to `ROMS:/galla/n64-core-options.cfg` (edit from a PC; delete to restore the defaults). ParaLLEl N64 is offered in the Core Installer as an alternative; it must be a GLES (or GL-free) aarch64 build to load.
Sega Dreamcast uses Flycast (upstream release, built with CMake `LIBRETRO=ON`, GLES 3 renderer, arm64 dynarec, no Vulkan). Put games in `ROMS:/roms/dreamcast/` (or any folder named `dreamcast`); `.gdi` and `.cdi` are recognised anywhere, while `.chd` / `.cue` need the folder because other CD systems share them. The `.bin` / `.raw` tracks next to a `.gdi` are hidden. As on N64 the D-pad also drives the left stick. Core options (640x480, threaded rendering, automatic frame skip, audio DSP off) are written once to `ROMS:/galla/dreamcast-core-options.cfg`. Naomi / Atomiswave arcade sets are not set up as a system.
Neo Geo uses Geolith, which loads `.neo` files (one file per game, converted from MAME sets with the tools in the Geolith project), not MAME `.zip` sets; put them in `ROMS:/roms/neogeo/` (`.neo` is recognised anywhere). It needs `neogeo.zip` in `ROMS:/bios/`. Core options (MVS hardware) are written once to `ROMS:/galla/neogeo-core-options.cfg`; set `geolith_system_type` to `aes` or `uni` from a PC. Neo Geo CD discs (`.cue` / `.chd`) work if you set the Geolith core on them in the options menu and add `neocd.zip` / `neocdz.zip` to `bios`. FinalBurn Neo is offered in the Core Installer for `.zip` sets.


### Sega / Nintendo Triforce (Dolphin core)

Triforce arcade games run in RetroArch with the **Dolphin libretro core** (`dolphin_libretro.so`, package `galla-core-dolphin`), which carries Triforce support and switches to Triforce mode by itself when it detects a Triforce game. Only Triforce is set up: there is no GameCube or Wii system. It is an ordinary core like the others: it lives in the root filesystem, uses RetroArch's controls, in-game menu, saves and states, and is listed under Configuration > Emulators.

- Games go in `ROMS:/roms/triforce/` (the folder name is required: `.iso` is shared with other systems). Use one **decrypted `.iso` per game**, not MAME archives.
- **Firmware:** Triforce needs `segaboot.gcm`, which you supply. Put it in `ROMS:/bios/` (or `ROMS:/bios/triforce/`); it is copied to the core's user folder, `ROMS:/galla/saves/dolphin-emu/User/Triforce/`, the first time a Triforce game starts. A copy already there is kept. If you used the old standalone Dolphin, the copy in `ROMS:/galla/dolphin/Triforce/` is picked up the same way.
- **Dolphin's data:** the core needs Dolphin's `Sys` folder. It ships inside the root filesystem (`/usr/share/galla/dolphin-emu/Sys`) and `galla-session` points the core's system directory at it for Triforce launches, so nothing has to be copied to `ROMS:/bios`.
- **Pad:** map the Triforce controls (Coin, Service, Test) with RetroArch's own controls menu (in-game menu, or Applications > RetroArch). There is no separate Dolphin Setup any more. The D-pad also drives the left analog stick, as for N64 and Dreamcast.
- **Core options:** a profile is written once to `ROMS:/galla/triforce-core-options.cfg` (hardware renderer, native resolution, **separate CPU thread off**: on aarch64 the core's default of the ARM64 JIT plus a separate CPU thread is reported to hang on start). Edit it from a PC, or use Configuration > Emulators. Delete it to get the defaults back. RetroArch is pinned to the two fast cores for this core, like Dreamcast.
- The Mali-G52 and two Cortex-A75 cores are well below what Dolphin is normally run on: some games may not reach full speed.
- **Upgrading from the standalone Dolphin:** `ROMS:/galla/dolphin.sqfs` is deleted by the next update, the Dolphin Setup entry in Applications is removed, and a game or folder that had Dolphin picked as its core now uses this core. The old `ROMS:/galla/dolphin/` folder is no longer used and can be deleted.

### Sega Model 1 / 2 / 3 (standalone Keisho)

Sega Model 1, 2 and 3 arcade games run in standalone **[Keisho](https://github.com/Keisho-Emu/Keisho)** (pinned to v0.9.64 in `package/emulators/standalone/galla-keisho`).

- Keisho draws through SDL3's KMS/DRM backend, so it needs no compositor. It is built with the software and OpenGL ES 3.1 renderers (no Vulkan: Panfrost has none) and is not in the initramfs: `board/rg-rotate/offload-keisho.sh` packs the binary and its data folder into `keisho.sqfs` (staged for `ROMS:/galla/keisho.sqfs`, loop-mounted at `/opt/keisho` by `galla-keisho`).
- **Software renderer is the default** (the Mali-G52 only has GLES, and Keisho's README recommends software without a strong GPU). Change it in Keisho's menu, or with `--graphics-backend` in `ROMS:/galla/keisho-args`.
- Games are MAME-style `.zip` sets in `ROMS:/roms/model1/`, `model2/` and `model3/`. Keisho identifies them by CRC32, so one launcher script (`galla-keisho`) serves all three. Parent sets and BIOS zips go in the same folder as the game. Model 1 and 3 fall back to the Model 2 folder when theirs is empty.
- Everything Keisho saves (`keisho.ini`, NVRAM, save states, screenshots, textures) is in `ROMS:/galla/keisho/`. The log of the last run is `ROMS:/galla/keisho-last.log`.
- `galla-keisho` pins Keisho to the two fast Cortex-A75 cores (its speed depends on one fast core) and sets the performance governor for the game.
- **Menu + Select** quits the game (`galla-quitwatch`); Keisho's own Guide (= Menu) + Start also quits. **Menu + A** opens Keisho's settings. *Applications > Keisho Setup* opens its game picker and settings with no game loaded.
- Optional files in `ROMS:/galla/`: `keisho-args` (extra command-line options), `sdl-gamecontrollerdb.txt` (extra gamepad mappings), `env.sh`.
