> **Technical Wiki Documentation:** [docs/wiki/Home.md](docs/wiki/Home.md) | [Architecture](docs/wiki/Architecture.md) | [Modules](docs/wiki/Modules.md) | [API Reference](docs/wiki/API-Reference.md)

<p align="right"><a href="README.md">Polski</a> | <strong>English</strong> | <a href="CHANGELOG.md">Changelog (PL)</a> | <a href="CHANGELOG_EN.md">Changelog (EN)</a> | <a href="ROADMAP.md">Roadmap (PL)</a> | <a href="ROADMAP_EN.md">Roadmap (EN)</a></p>

<div align="center">
  <img src="docs/logo_v2.png" alt="AURA-3D AGA Engine" width="520" />
  <h1>AURA-3D AGA Engine v2.0.7</h1>
  <p><strong>Bare-metal, modular 3D AGA engine for Commodore Amiga 1200 (MC68020+) and THEA1200 — native 640×480 Non-Interlaced (256 colors, 50 Hz)</strong></p>
  <p>
    <a href="https://github.com/malek69/aura3d-aga-engine/releases/aura3d_demo_v2_AGA_THEA1200.lha">Download showcase demo v2.0.3 .LHA (THEA1200 / A1200)</a> &bull;
    <a href="https://github.com/malek69/aura3d-aga-engine/releases/aura3d_demo_v2_AGA_THEA1200_FSUAE.zip">Download showcase demo v2.0.3 FS-UAE .ZIP</a> &bull;
    <a href="CHANGELOG_EN.md">Changelog</a>
  </p>
</div>

---

## `Aura3D Battle Cinematic` Tech Demo (`v2.0.7` — `demo_battle/`)

New cinematic battle demo running on **`Aura3D v2.0.7`** (`640×480`, 256-color AGA, `50 Hz`, ProTracker `.MOD`):
- **4 cinematic 3D camera shots** (`SPACE` switches shot, `ESC / LMB` exits): `CRUISER FLYBY`, `VIPER CHASE CAM`, `ENEMY CHASE CAM`, `BATTLE PANORAMA`.
- **2 capital ships + 4 AI fighters (2v2):** real `a3d_ai_step` + `a3d_phys_step`, automatic capital-ship LOD (`lodm` / `lod1`).
- **Thick continuous 3D laser beams (`engine/aura3d_beams.i`):** dynamic `16..256` steps, `2×2` core + `4×4` glow, forward-cone firing (`(tgt - src) · fwd > 0`), broadside salvos + particles.
- **Performance:** **`10–15 FPS` on physical THEA1200**, **`50 FPS` on PC (Amiberry)**.

| CAM 1/4: Cruiser Flyby | CAM 2/4: Viper Chase Cam | CAM 3/4: Enemy Chase Cam |
| :---: | :---: | :---: |
| <img src="docs/screenshots/aura3d_battle_cruiser_flyby.jpg" width="280"> | <img src="docs/screenshots/aura3d_battle_viper_chase.png" width="280"> | <img src="docs/screenshots/aura3d_battle_enemy_chase.jpg" width="280"> |

---

## Engine Showcase Demo (`v2.0.3` — latest built demo package)

> **Note:** the engine source in this repository is at **`v2.0.7`** (all `8` AGA hardware sprites `SPR0`–`SPR7`, `a3d_atan2_256`/`AUD2` fixes, `~45°` banking, `asr #5` inertia, arena leash, `(0,0)` needle filter), while the latest prebuilt showcase demo package remains **`v2.0.3`**.

The demo showcases **native AGA `640×480` Non-Interlaced (8 bitplanes = 256 colors)**, system-friendly HAL (`OpenScreenTagList` + `AllocScreenBuffer`), **16-bit Z-Buffer (`614,400 B`)**, `64×64` UV texture mapping + Environment Mapping, 128 Z-tested 3D stars, and 4-channel ProTracker `.MOD` audio (`pt_player.i`, 50 Hz VBL).

| 1. Titanium-Gold Trefoil Knot 3D | 2. *Aether Falcon 3D* Starfighter | 3. Reactor Ring + 2 Orbiting Cores | 4. Trefoil Knot + Orbiting Cores (Z-Buffer) |
| :---: | :---: | :---: | :---: |
| <img src="docs/v2_showcase_1.png" width="210"> | <img src="docs/v2_showcase_2.png" width="210"> | <img src="docs/v2_showcase_3.png" width="210"> | <img src="docs/v2_showcase_4.png" width="210"> |

### Requirements & Measured Performance
- **Target Hardware:** **THEA1200**, **Amiga 1200 / 4000 (`MC68040` / `MC68060`)**, **FS-UAE / WinUAE / Amiberry** (`2–4 MB Chip RAM + 8 MB Fast RAM`, AGA, WHDLoad Slave v17).
- **Performance Note (`640×480`, 256 colors, `50 Hz`):** in *Astral Frontier: Solaris v2.0.6* on **PC (Amiberry `68020` JIT, identical `.cfg`)** it runs at **`25–50 FPS`**, and on **physical THEA1200** (Allwinner H6 + Linux + Amiberry) at **`2–5 FPS`** in full battle (with `LOD_MID`) and up to **`12 FPS`** with fighters only. Engine code is 100% JIT-clean (`0` writable variables in `section code`, zero FPU/040) and ready for future **`Emu68` / `AGAStorm`**.
- **Exit demo:** `LMB` (left mouse button) or `ESC`.

---

## Aura3D AGA Engine Architecture (`v2.0.6` — actual `engine/` state)

Written in pure **Motorola M68k assembly (`vasmm68k_mot`)** with zero C/C++ overhead or external libraries:

### 1. Modular 3D Pipeline (`engine/aura3d_*.i`)
- **`aura3d_v2.i`** — main integration header for the 3D pipeline and submodules.
- **`aura3d_scene.i`** — camera-independent 3D scene (`a3d_ents`: `16` entities × `64 B`) and `a3d_scene_local_to_world`.
- **`aura3d_physics.i`** — 3-axis `X/Y/Z` physics (0% camera coupling), `A3D_ENT_F_CAPITAL` mass handling, 3-sphere hull collision.
- **`aura3d_ai.i`** — generic camera-independent 3D combat AI.
- **`aura3d_camera.i` & `aura3d_math.i`** — level-horizon `LookAt` camera (`Ry=0`), `a3d_cam_follow_entity`, `3×3` rotation matrices, `Z_NEAR = 220`, sentinel `$7fff7fff`.
- **`aura3d_clip.i`** — Sutherland–Hodgman triangle clipping at `A3D_Z_NEAR = 220`.
- **`aura3d_beams.i`** — 3D energy beams with screen-space rejection.
- **`aura3d_mesh.i`, `aura3d_raster.i`, `aura3d_particles.i`, `aura3d_envmap.i`** — `64×64`/`128×128` UV rasterizer, 16-bit Z-Buffer (`614,400 B`), directional lighting (`aura3d_calc_cam_sun`), hierarchical sub-objects (`draw_subobject_v2`), 64 3D particles, 128 3D stars, and environment mapping.

### 2. Non-IRQ Paula DMA Audio Subsystem (`engine/paula_hal.i`, `engine/paula_mixer.i`)
- **Zero Level 4 IRQ conflicts** during AmigaDOS I/O and AGA screen switching.
- **`AUD0` / `AUD1`:** double-buffered `28 kHz` stereo music streaming in Chip RAM (`2 × 8192 B`) driven by `INTREQR` (`$dff01e`).
- **`AUD2`:** **2-voice additive SFX mixer** with `[-127..+127]` saturation.
- **`AUD3`:** priority `16 kHz` voice channel (`s16be`) with **music auto-ducking** (`18 → 10`) during speech.
- Double-tick deduplication (`p14_last_vbl`) and 2-raster-line `VHPOSR` delay before DMA restarts.
- *(Note: the older `v2.0.3` showcase demo uses ProTracker `.MOD` playback via `pt_player.i`.)*

### 3. AGA Hardware Layer, C2P & IPC (`engine/`)
- **`gfx_engine.i` & `thea1200_hw.i`:** system-friendly HAL (`OpenScreenTagList` + `AllocScreenBuffer`), VBL double-buffering, 24-bit palette (`LoadRGB32` / `BPLCON3`), THEA1200 USB/DB9 input.
- **`c2p_chunky.i` & `fast_clear.i`:** `c2p_640x480_to_aga` converter (`307,200 B` Chunky → 8 AGA bitplanes) and fast buffer clearing (`clear_chunky`, `clear_zbuffer_v2`).
- **`engine_ipc.i` (`ABI v2.0`) & `disk_loader.i`:** shared screen buffers and continuous music playback with `vector_engine_unified.i`, plus streaming disk loader.
- **Additional utility modules in `engine/`:** `paula14_dsp.i`, `pt_player.i`, `hud_fps.i`, `terrain_3d.i`, `voxel_space.i`, `lens_flare.i`, `copper_sky.i`, `whdload_slave.s`.

## Developer Tools (`tools/`)

- **`tools/gen_aura_showcase.py`** — generates the 3D showcase scenes (Trefoil Knot, *Aether Falcon*, Reactor Ring, Orbiting Cores), `64×64` texture bank, `shade_lut_v2.bin`, and `pal256.bin`.
- **`tools/build_demo.py`** — M68040 assembler driver (`vasmm68k_mot -m68040`), WHDLoad Slave builder, and `.lha` / `_FSUAE.zip` packager.
- **`tools/mesh_conv.py` & `tools/pack_scenes.py`** — Wavefront `.obj` converter and binary asset packer for `disk_loader.i`.
- **`tools/png_to_aga.py`, `tools/gen_phong_lut.py`, `tools/gen_recip_table.py`, `tools/audio_conv.py`, `tools/mod_synth.py`** — AGA graphics converters, 16.16 reciprocal & Phong normal LUT generators, and audio tools.

```bash
# Generate assets and build showcase demo packages (.lha + _FSUAE.zip):
python3 tools/gen_aura_showcase.py
python3 tools/build_demo.py --profile thea1200
```

## Shared Modules with `amiga1200-vector-engine`
- **AGA Hardware Layer (`640×480`):** `gfx_engine.i`, `c2p_chunky.i`, `fast_clear.i`, `thea1200_hw.i`.
- **IPC & I/O:** `engine_ipc.i` (`ABI v2.0`), `disk_loader.i`.
- **Paula DMA Audio:** `paula_hal.i`, `paula_mixer.i`, `paula14_dsp.i`, `pt_player.i`.
- **Vector core:** `vector_engine_unified.i`.
