> **Technical Wiki Documentation:** [docs/wiki/Home.md](docs/wiki/Home.md) | [Architecture](docs/wiki/Architecture.md) | [Modules](docs/wiki/Modules.md) | [API Reference](docs/wiki/API-Reference.md)

<p align="right"><a href="README.md">Polski</a> | <strong>English</strong> | <a href="CHANGELOG.md">Changelog (PL)</a> | <a href="CHANGELOG_EN.md">Changelog (EN)</a> | <a href="ROADMAP.md">Roadmap (PL)</a> | <a href="ROADMAP_EN.md">Roadmap (EN)</a></p>

<div align="center">
  <img src="docs/logo_v2.png" alt="AURA-3D AGA Engine" width="520" />
  <h1>AURA-3D AGA Engine v2.1.0</h1>
  <p><strong>Bare-metal, modular 3D AGA engine for Commodore Amiga 1200 (MC68020+) and THEA1200 — native 640×480 PAL HIRES LACE (256 colors, 50 Hz, BEAMCON0 = $0020)</strong></p>
  <p>
    <a href="https://github.com/malek69/aura3d-aga-engine/releases/tag/v2.1.0"><strong>Download Aura3D v2.1.0 (14-bit Paula &amp; atomic VBL)</strong></a> &bull;
    <a href="CHANGELOG_EN.md">Changelog</a> &bull;
    <a href="docs/wiki/Home.md">Wiki</a>
  </p>
</div>

---

## Battle Tech Demo: `Aura3D Battle Cinematic` (`v2.0.9-battle`)

Official cinematic tech demo showcasing **`Aura3D v2.0.9`** in native **`640×480`, 256-color AGA, `50 Hz` PAL** with ProTracker `.MOD` music:

- **4 cinematic 3D camera shots** (auto-advances every `6 s`, `SPACE` switches shot, `ESC` / `LMB` exits):
  1. `CAM 1/4 CRUISER FLYBY` — flyby along the port side of the blue cruiser.
  2. `CAM 2/4 VIPER CHASE CAM` — chase camera behind the blue AI fighter (`a3d_cam_follow_entity`).
  3. `CAM 3/4 ENEMY CHASE CAM` — reverse chase camera behind the red AI fighter.
  4. `CAM 4/4 BATTLE PANORAMA` — wide panorama of the 2v2 skirmish and both capital ships.
- **2 capital ships + 4 AI fighters (2v2):** camera-independent `a3d_ai_step` and `a3d_phys_step`, automatic capital-ship LOD (`lodm` / `lod1` beyond `d6 > 2800`).
- **Thick continuous 3D laser beams (`engine/aura3d_beams.i`):** dynamic `16..256` steps, `2×2` core + `4×4` glow, forward-cone firing (`(tgt - src) · fwd > 0`), broadside salvos, and 3D particles.
- **Performance:** **`10–15 FPS`** on physical **THEA1200**, **`50 FPS`** on **PC (Amiberry)**.

| CAM 1/4: Cruiser Flyby | CAM 2/4: Viper Chase Cam | CAM 3/4: Enemy Chase Cam |
| :---: | :---: | :---: |
| <img src="docs/screenshots/aura3d_battle_cruiser_flyby.jpg" width="280"> | <img src="docs/screenshots/aura3d_battle_viper_chase.png" width="280"> | <img src="docs/screenshots/aura3d_battle_enemy_chase.jpg" width="280"> |

### Requirements & Packages (`v2.0.9-battle`)
- **Target Hardware:** **THEA1200**, **Amiga 1200 / 4000 (`MC68020` / `MC68040` / `MC68060`)**, **FS-UAE / WinUAE / Amiberry** (`2–4 MB Chip RAM + 8 MB Fast RAM`, AGA, WHDLoad Slave v17).
- **Packages in [GitHub Releases](https://github.com/malek69/aura3d-aga-engine/releases/tag/v2.0.9-battle)** (universal — works on `68020`/`030`/`040`/`060`, **Emu68**, and **THEA1200**):
  - `Aura3D_Battle_AGA_THEA1200.zip` — ready-to-use USB package (`.hdf` + `.cfg`)
  - `Aura3D_Battle_AGA_FSUAE_WinUAE.zip` — package for **FS-UAE / WinUAE**
  - `Aura3D_Battle_AGA.lha` — WHDLoad archive for real Amiga / Workbench
- Engine code is 100% JIT-clean (`0` writable variables in `section code`, zero FPU/040) and ready for **`Emu68` / `AGAStorm`**.

---

## Engine Architecture (`v2.1.0` — `engine/`)

Written in pure **Motorola M68k assembly (`vasmm68k_mot`)** with zero C/C++ overhead or external libraries:

### 1. Modular 3D Pipeline (`engine/aura3d_*.i`)
- **`aura3d_v2.i`** — main integration header for the 3D pipeline and submodules.
- **`aura3d_scene.i`** — camera-independent 3D scene (`a3d_ents`: `16` entities × `64 B`) and `a3d_scene_local_to_world`.
- **`aura3d_physics.i`** — 3-axis `X/Y/Z` physics (0% camera coupling), `A3D_ENT_F_CAPITAL` mass handling, sphere-to-sphere collisions.
- **`aura3d_ai.i`** — generic 3D combat AI (`ATTACK_RUN ↔ EVADE`, smooth `roll` LERP, thruster inertia).
- **`aura3d_camera.i` & `aura3d_math.i`** — level-horizon `LookAt` camera (`Ry=0`), `a3d_cam_follow_entity`, `3×3` rotation matrices, `Z_NEAR = 220`, sentinel `$7fff7fff`.
- **`aura3d_clip.i`** — Sutherland–Hodgman triangle clipping at `A3D_Z_NEAR = 220`.
- **`aura3d_beams.i`** — continuous 3D energy beams with dynamic `16..256` steps, `2×2` core, `4×4` glow, and screen-space rejection.
- **`aura3d_mesh.i`, `aura3d_raster.i`, `aura3d_particles.i`, `aura3d_envmap.i`** — `64×64`/`128×128` UV rasterizer, 16-bit Z-Buffer (`614,400 B`), directional lighting (`aura3d_calc_cam_sun`), sub-objects (`draw_subobject_v2`), 64 3D particles, 128 3D stars via `recip_table_32`, and environment mapping.

### 2. AGA Hardware Layer, Sprites & C2P (`engine/`)
- **`gfx_engine.i` & `thea1200_hw.i`:** bare-metal `640×480` 256-color HAL (custom AGA copperlist, VBL double-buffering, `BPLCON3`), all **8 AGA hardware sprites (`SPR0`–`SPR7`, `50 Hz`)**, and THEA1200 USB/DB9 input.
- **`c2p_chunky.i` & `fast_clear.i`:** fast `c2p_640x480_to_aga` converter (`307,200 B` Chunky → 8 AGA bitplanes) and buffer clearing (`clear_chunky`, `clear_zbuffer_v2`).
- **`engine_ipc.i` (`ABI v2.0`) & `disk_loader.i`:** shared screen buffers and continuous music playback with `vector_engine_unified.i`, plus disk loader.

### 3. Paula DMA Audio (`engine/paula_hal.i`, `engine/paula_mixer.i`, `engine/pt_player.i`)
- **`AUD0` / `AUD1`:** double-buffered `28 kHz` stereo music streaming (`2 × 8192 B`) driven by `INTREQR` (`$dff01e`).
- **`AUD2`:** 2-voice additive SFX mixer with `[-127..+127]` saturation.
- **`AUD3`:** priority `16 kHz` voice channel (`s16be`) with music auto-ducking (`18 → 10`).
- **`pt_player.i`:** ProTracker `.MOD` player at `50 Hz VBL` (used in `demo_battle/`).

---

## Building from Source (`tools/`)

```bash
# Builds Aura3D Battle Cinematic (.lha + _FSUAE.zip + bootable 9 MB .hdf):
python3 tools/build_both_demos.py --demo battle --profile all

# Or a single profile:
python3 tools/build_both_demos.py --demo battle --profile thea1200
```

Other tools in `tools/`: `mesh_conv.py`, `pack_scenes.py`, `png_to_aga.py`, `gen_phong_lut.py`, `gen_recip_table.py`, `gen_wiki.py`, `audio_conv.py`, `mod_synth.py`.

---

## Archived Showcase Demo (`v2.0.3` — `demo_v1/`)

The earlier 4-object showcase demo (*Trefoil Knot*, *Aether Falcon*, *Reactor Ring*, *Orbiting Cores*) remains in the repository for history (`demo_v1/`).

| 1. Trefoil Knot 3D | 2. *Aether Falcon 3D* | 3. Reactor Ring | 4. Knot + Cores (Z-Buffer) |
| :---: | :---: | :---: | :---: |
| <img src="docs/v2_showcase_1.png" width="210"> | <img src="docs/v2_showcase_2.png" width="210"> | <img src="docs/v2_showcase_3.png" width="210"> | <img src="docs/v2_showcase_4.png" width="210"> |

## Shared Modules with `amiga1200-vector-engine`
- **AGA Hardware Layer (`640×480`):** `gfx_engine.i`, `c2p_chunky.i`, `fast_clear.i`, `thea1200_hw.i`.
- **IPC & I/O:** `engine_ipc.i` (`ABI v2.0`), `disk_loader.i`.
- **Paula DMA Audio:** `paula_hal.i`, `paula_mixer.i`, `paula14_dsp.i`, `pt_player.i`.
- **Vector core:** `vector_engine_unified.i`.
