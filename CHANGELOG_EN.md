# Changelog — AURA-3D AGA Engine

> [Polski (PL)](CHANGELOG.md) | [README (EN)](README_EN.md) | [Wiki](docs/wiki/Home.md)

Chronological release history of the **AURA-3D AGA Engine** for Commodore Amiga 1200 (M68020+ / AGA / 256 Colors) and THEA1200.

---

## [v2.1.0] — 2026-12-29 (True `14-bit` Paula Software Mixer `28 150 Hz`, Atomic `wait_vbl`, `-136.7 KB` Chip RAM)

- **True `14-bit` Paula software mixer (`engine/paula_hal.i`, `engine/paula_mixer.i`):** hardware pairing `AUD0+AUD3` (L) and `AUD1+AUD2` (R) (`vol=64+1`, `DMACON=$820f`, `28 150 Hz`), mixing music + 2× `16-bit BE` SFX + `16 kHz → 28 150 Hz` voice (`16.16`), saving `136.7 KB` of Chip RAM (`chip_mod = 16 514 B`).
- **Atomic `wait_vbl` (`engine/gfx_engine.i`):** moved `bm_set_cop_planes` after the `VPOSR` wait.
- **Display mode alignment in docs (`README_EN.md`, `Wiki`):** replaced outdated `Non-Interlaced` / `31 kHz` claims with the actual **`640×480 PAL HIRES LACE` (`BEAMCON0 = $0020`, `LOF` in VBL)** mode used across Kickstart 3.1 and THEA1200 without `DEVS:Monitors/Multiscan`.

## [v2.0.9-battle] — 2026-12-28 (`Aura3D Battle Cinematic`: **avg `17 FPS` THEA1200** / **`50 FPS` Amiberry**, `LODM`, `2×2` Blocks, `pt_ready`)

### Real THEA1200 Results (`640×480`, 256-color AGA, `50 Hz` PAL)
- **`9–12 FPS` → avg `17 FPS`** (brief dips to `10 FPS` in 2 shots), full **`50 FPS`** in Amiberry 8.6.1.
- **`fs-uae` (`68040 JIT`):** new build `10–12 FPS` vs baseline `v2.0.8` (`08–10 FPS`).

### Changes
- **Math (`engine/aura3d_math.i`):** zero stack ops in `.tp_lp` (`a4/a5/a6` saved via `movem.l d0-d7/a0-a6`), early `Z_NEAR` reject (`rz >= 220`), zero `divs.w`/`divs.l` for `rz = 220..8190` via `recip_table_32` + `rz >> 2`.
- **Mesh (`engine/aura3d_mesh.i`):** removed `6× muls.w` directional lighting and dead `aura3d_calc_cam_sun`, restored `lea v2_tri_pkt,a4`, slimmed culling to `Z-near` + unsigned guard-band `[-64..703]×[-64..447]` + `(0,0)` guard.
- **Rasterizer (`engine/aura3d_raster.i`):** **`2×2` UV-textured block rendering** for distant triangles (`sz0 >= 12000`, `rz >= 3000`), hoisted `lea recip_table_32,a6`, synced `a3d_clip_ymax`, safe `tst.w v2_uv_anim_u/v`.
- **Models & `LOD` (`demo_battle/main.s`):** removed holey `fs2_mara_lod1` (`94` tris, `37%` open edges), wired **`LOD0`** (`<= 2200`) → **`LODM`** (`330–336` tris) → **`LOD1`** (`> 5500` for `fs2_hercules`), lowered capital `LODM → LOD1` threshold from `7500` to **`5000`**.
- **Audio stability (`engine/pt_player.i`):** added **`pt_ready`** guard preventing `VBL` from calling `pt_music` before `pt_init` finishes.

### Trade-offs & Lessons Learned
- **Single-sided backface culling stays OFF** on *non-manifold* meshes.
- **`.flat_span_y` disabled (`a3d_flat_dist = 32767`)** and `tst.l v2_uv_anim_u` changed to `tst.w`, eliminating silent restarts / cut music.
- **`fs2_mara_lod1` vs `fs2_mara_lodm`:** jumping `852 → 94` tris destroyed the silhouette; adding `330`-tri `LODM` + `2×2` distant rendering kept visuals clean at avg **`17 FPS`**.

---

## [v2.0.8-battle] — 2026-12-27 (`Aura3D Battle Cinematic`: **`9–12 FPS` THEA1200** / `50 FPS` PC, `384`-Line Window, CIA-A Keyboard)
- **Letterbox window optimization `y = 48..431` (`384` lines, `-20%`):** added `clear_chunky_win`, `clear_zbuf_win` (`engine/fast_clear.i`) and `c2p_win_384_to_aga` (`engine/c2p_chunky.i`). Full `480` lines run only on startup, FPS refresh, or camera switch.
- **Reliable Amiga keyboard (`SPACE` / `ESC`):** direct `$bfec01` read + `demo_last_sdr` + **2-rasterline `$dff006` ACK handshake** in `vbl_poll_kbd_lmb`.
- **Full capital ship meshes:** raised `LODM -> LOD1` threshold to **`7500`** (`321` / `389` verts instead of `89/96` monoliths).
- **Beams, particles & battle choreography:** screen-space 3D beam clipping (`engine/aura3d_beams.i`), thin fighter lasers (`a3d_beam_thin = 1`) vs thick `4×4` `CAPITAL` salvos, mutual fighter fire (`Slot 0 ↔ Slot 2`) and heavy torpedo (`Slot 3 → Slot 4`) driven by `demo_frame_cnt`, short hit flashes (`engine/aura3d_particles.i`).

---

## [v2.0.7] — 2026-12-26 (8 AGA Sprites `SPR0..7`, `a3d_atan2_256` & `AUD2` Fixes, `~45°` Banking & Faster Rasterizer)
- **All 8 AGA hardware sprites (`SPR0`–`SPR7`, `50 Hz`, `BPLCON4=$00ff`)** in `engine/gfx_engine.i`: `bm_update_sprites`, `spr_hud_timeout` watchdog, crosshair (`SPR0`), hit marker (`SPR1`), `LOCK` (`SPR2`), arrows `← → ↑ ↓` (`SPR3`–`SPR6`), and pulsing `ALERT` (`SPR7`).
- **Critical `a3d_atan2_256` register fix:** both call sites in `engine/aura3d_ai.i` and `engine/aura3d_math.i` now pass **`(d1=dx, d3=dz)`** (fixes diagonal `45°` AI flight and `cam_yaw`).
- **`AUD2` SFX dropout fix (`engine/paula_mixer.i`):** removed the `p14_sfx_running` early exit so `AUD2` always restarts DMA on `p14_sfx_b0` instead of looping on silence `p14_zero_b0`.
- **3D AI physics (`engine/aura3d_ai.i`):** curved perpendicular `EVADE`, **`asr.l #5`** engine inertia, cinematic **`~45°`** banking (`roll LERP /8`), steady heading for `CAPITAL` ships, and arena leash (`±9500`, `Z: -3500..14500`).
- **Performance & render quality:**
  - `engine/aura3d_mesh.i`: dynamic **`a3d_flash_boost`** lighting, `aura3d_draw_starfield` via **`recip_table_32`** (zero `divs.l d2` and `mulu.w #640`), tighter **`180 × 180 px`** edge filter + degenerate **`(0, 0)`** vertex rejection;
  - `engine/aura3d_envmap.i`: replaced **`7× mulu.w #6,d0`** with `68020` scaled indexing (`lea (a1,d0.w*2)` + `2× add.w` + `adda.w`).

---

## [v2.0.6] — 2026-12-26 (100% JIT-Clean `section code`, Turbo Rasterizer & Hardware `hw_vbl_cnt`)
- **Full JIT-clean `section code` (zero writable variables in `code`, zero FPU/68040):** moved hot variables in `c2p_chunky.i`, `gfx_engine.i`, `engine3d_core.i`, `aura3d_envmap.i`, `particle_trail.i`, `engine_ipc.i`, `hud_fps.i`, and `copper_sky.i` to `data_p`/`bss_p`.
- **Hardware `hw_vbl_cnt` counter (`50 Hz INTB_VERTB`)** in `engine/gfx_engine.i`.
- **Rasterizer & fast-clear optimizations:**
  - `flat-shaded textured` + `4× unroll` (`A3D_FLAT_PX`) in `draw_uv_gouraud_z_tri` (`engine/aura3d_envmap.i`).
  - `scan_gouraud_edge` without `mulu.w #40` or in-loop clipping; steps kept in registers `d0/a0/a1/a2`.
  - `draw_mesh_v2` without `3× mulu.w #6` (`engine/aura3d_mesh.i`) plus removed `mulu.w #40/#640` and `divs.w #3`.
  - `12-reg movem.l` in `clear_chunky` and `clear_zbuffer_v2` (`engine/fast_clear.i`).
- **Ready for `Emu68` / `AGAStorm`** (pure bare-metal `M68020` integer + AGA `640×480` 256 colors `50 Hz`).

---

## [v2.0.5] — 2026-12-26 (Modular 3D Core, Free LookAt Camera & 2-Voice Dual-Bus Audio)
- **New fully decoupled engine modules (`engine/aura3d_v2.i`, 0% game & camera coupling):**
  - `engine/aura3d_scene.i`: generic 3D entity registry (`a3d_ents`, `16 × 64 B`, mass, radius, `ALIVE/CAPITAL/PLAYER` flags) + `a3d_scene_local_to_world` (full `3×3` transform for hardpoints/cockpits/nozzles).
  - `engine/aura3d_physics.i`: pure 3-axis `X/Y/Z` rigid-body physics (0% camera), mass-aware separation (`A3D_ENT_F_CAPITAL`), and 3-sphere hull fit (`r=820`) for capital ships.
  - `engine/aura3d_ai.i`: standalone 3D steering (`ATTACK_RUN <-> EVADE`, `a3d_atan2_256(-dx, dz)`, LERP `roll /4`, smooth turn curve `asr #4`, high arc evade `±680`, 32-bit inertia).
  - `engine/aura3d_camera.i`: free observer camera (`a3d_cam_look_at_pos` with level horizon `Ry=0` + 360° skybox sync, and `a3d_cam_follow_entity`).
  - `engine/aura3d_beams.i`: generic 3D energy beam renderer (`a3d_draw_beam_3d`, 64-step interpolation, screen-space culling `16..623 × 12..468`).
- **Clipping & Rasterizer:** Sutherland–Hodgman `A3D_Z_NEAR = 220` (`a3d_clip_tri_znear`), `aura3d_isqrt32`, sentinel `$7fff7fff`, tight guard-band `[-32..671] × [-32..511]`, UV anim fix on `xl < 0`.
- **Paula Audio (`paula_hal.i`, `paula_mixer.i`):** Dual-Bus (`AUD2` SFX `28.15 kHz`, `AUD3` voice `16 kHz` up to `4.01 s`), `vbl_tick` deduplication, 2-line `VHPOSR` DMA wait, VBL-deferred zero queue, 2-voice additive mixing with `[-127..+127]` saturation, and music auto-ducking (`18 → 10`).
- **Wiki:** regenerated full reference (`869` procedures in `docs/wiki/`).

---

## [v2.0.4] — 2026-12-26 (Bare-Metal AGA 640×480, Paula Chip RAM Audio & 32-bit Kalms C2P)
*Synced from Astral Frontier: Solaris v2.0.4:*
- **Bare-Metal AGA `640×480` (`engine/gfx_engine.i`):** custom `bm_copper` copperlist (256 colors, 24-bit palette across 8 `BPLCON3` banks, `0× LoadRGB32`), double buffering in `chip_gfx,bss_c`, `LOF` switching in `vbl_music_server`, `DIWSTOP=$1cc1` (exact `480` lines), hardware `VPOSR` `wait_vbl`.
- **32-bit Mikael Kalms C2P (`engine/c2p_chunky.i`):** single-pass `c2p1x1_8_c5` (zero lookup tables/multiplies, `1000/1000` bit-exact, `7.0×` faster on `Turbo 68040 JIT`).
- **Paula Chip RAM Audio (`engine/paula_hal.i`, `engine/paula_mixer.i`):** `section chip_mod,data_c` (`MEMF_CHIP`), `32,768` B (`1.16 s`) double buffer @ `28,150 Hz` (`signed 8-bit PCM`), 4-line DMA latch wait.
- **Rasterizer & Peripherals (`engine/aura3d_raster.i`, `engine/thea1200_hw.i`):** inner loop `.px_lp` cleanup and bare-metal `aga_apply_24bit_fade` via `load_aga_256_palette`.
- **Docs:** added `docs/wiki/Home.md` links to `README.md` / `README_EN.md` and regenerated Wiki.

---

## v2.0.3 — Modular 3D Architecture (16 Modules), 3D Directional Lighting, Subobjects & Interrupt-Free Paula DMA Audio (2026-12-15)

- **Full 3D Pipeline Modularization (`engine/aura3d_*.i`):** Split `aura3d_v2.i` into 5 self-contained core modules (`aura3d_math.i`, `aura3d_mesh.i`, `aura3d_raster.i`, `aura3d_envmap.i`, `aura3d_particles.i`) with zero game-specific dependencies.
- **True 3D Directional Sun Lighting (`aura3d_calc_cam_sun`):** Fixed world-space sun vector transformed per frame into camera space for consistent 3D Lambertian shading across full `360°` rotation.
- **Hierarchical 3D Subobjects (`draw_subobject_v2`) & 3D Particles (`aura3d_particles.i`):** Added independently rotating 3D turrets and radar rings, a 128-star Z-buffered 3D starfield (`aura3d_draw_starfield`), and a 64-particle Z-buffered 3D particle system.
- **Interrupt-Free Paula DMA Audio Subsystem (`engine/paula_hal.i` + `engine/paula_mixer.i`):** Eliminated Level 4 IRQ audio glitches; channels `AUD0/1` stream `28 kHz` stereo music via hardware `INTREQR` double-buffer sync (`8192 B` per half-buffer), while `AUD2/3` drive priority SFX and voice playback with automatic silence gating.

## v2.0.0 — Native 3D AGA Engine: 640×480 Non-Interlaced (256 Colors), 16-bit Z-Buffer & HAL/IPC Unification (2026-12-10)

- **Native `640×480 Non-Interlaced AGA` (256 colors):** Upgraded `--profile thea1200` to full `640×480` (`307,200 B` Chunky + `614,400 B` 16-bit Z-Buffer, `2 MB ExpMem` in WHDLoad Slave) using `intuition.library` (`OpenScreenTagList` + `AllocScreenBuffer`) without locking AmigaDOS.
- **Full HAL & IPC v2.0 Unification with `amiga1200-vector-engine`:** Shares 7 modular core files (`engine_ipc.i` v2.0, `gfx_engine.i`, `c2p_chunky.i`, `fast_clear.i`, `disk_loader.i`, `vector_engine_unified.i`, `hp_meshes.i`).
- **New 4-Act Engine Showcase (`tools/gen_aura_showcase.py` + `demo_v1/main.s`):** Titanium-gold Trefoil Knot 3D (672 tris), *Aether Falcon 3D* starfighter, Reactor Ring with Z-buffered orbiting energy cores, and 128 Z-tested 3D stars.
- **MC68040 Fixes & Cleanup:** Fixed register `d4` (`ul`) clobbering in `draw_uv_gouraud_z_tri`, expanded `v2_g_edge_buf` to `480×40` bytes (`19,200 B`), preserved zero `d0` in `clear_chunky`, and cleaned up legacy `tools/` scripts.

---

## v1.16.1 — Z-Near Guard (`$ffff`) & Guard-Band Screen Cull (`engine/aura3d_v2.i`) (2026-12-01)

- **Camera-Space Z-Near Guard (`transform_and_project_verts`):** vertices behind or too close to the near plane (`Z < 20`) are tagged with `$ffff` instead of projecting with near-zero/negative depth, eliminating projection overflows and full-screen rasterizer glitches during close flybys of large 3D meshes.
- **Guard-Band Screen Cull in `draw_mesh_v2`:** immediate culling of triangles containing `$ffff` vertices or exceeding safe screen guard-band bounds (`-480..800`), while preserving the `lsl.w #4` 16-bit Z-Buffer scale required by water (`ground_grid.i`), planar shadows (`planar_shadow.i`), and reflections (`mirror_reflect.i`).
- **Release Packages (THEA1200 / MC68060 / Standard 020):** rebuilt `.lha`, `_FSUAE.zip`, `.adf`, and `v1.16.1` source archive.

---

## v1.16.0 — Vector Cutscene & Narrator Integration (`EngineIPCBlock` `VECT`) (2026-11-29)

- **Vector Cutscene Bridge (`engine/vec_cutscene_module.i`, `engine/engine_ipc.i`, `engine/eon_poly_player.i`, `engine/narrator_fx.i`):** seamless invocation of multi-color vector intros and briefings from the 3D engine via the 64-byte `EngineIPCBlock` (`VECT`) ABI with shared `chunky_buf`, smooth Letterbox transitions, continuous `.MOD` playback, and returned player choices (`` / ``).
- **Seed-Driven Story Generator (`tools/story_seed_gen.py`):** procedural sector, faction, and branching dialogue generator driven by world seed.

---

## [v1.15.1] - 2026-11-28
- **Synced with *Aether Falcon: Vanguard v0.3.0.0* (`engine/thea1200_hw.i`, `engine/flight_ctrl.i`):**
  - Full 8-bit `$DFF00A` mouse counter precision without sub-pixel truncation and fractional aim accumulator.
  - Full 3-axis 3D flight vector `(cam_x, cam_y, cam_z)` coupled with nose pitch (`user_pitch`) and heading (`cam_yaw`).

## [v1.15.0] - 2026-11-27

| <img src="docs/shot_v1150_1.png" width="240"> | <img src="docs/shot_v1150_2.png" width="240"> | <img src="docs/shot_v1150_3.png" width="240"> |
|:---:|:---:|:---:|
| **1. Cinema Letterbox & 24-Bit AGA Fade** | **2. Narrative & Portrait Engine (`cinematic_fx.i`)** | **3. 360° Voxel Space, Water & Gouraud 3D Meshes** |

- **360° Voxel Space 3D Terrain for MC68040 (`engine/voxel_space.i`):** incremental raymarching eliminating `muls.w` from the inner ray loop, `vx_row_lut` row address LUT, dynamic horizon pitch (`cam_pitch`), 320-column depth buffer (`vx_ybuf`), and animated sky reflections on water surfaces.
- **Gouraud 3D Meshes, Terrain Shadows & Particles (`engine/vec3d_engine.i`, `engine/aura3d_v2.i`):** 3D polygon rendering with `movem.l` Z-buffer clear, terrain-projected shadows underneath 3D objects (`vec3d_draw_ground_shadow`), 360° sun with atmospheric corona, 360° clouds, 32-slot 3D particle system, and Bresenham 2D line rasterizer.
- **Cinematic & Narrative Engine (`engine/cinematic_fx.i`):** smooth letterbox bar open/retract, dialogue box with animated portrait and typewriter text reveal, plus smooth camera interpolation.
- **THEA1200 Hardware Layer & 32-Bit C2P (`engine/thea1200_hw.i`, `engine/flight_ctrl.i`, `engine/c2p_chunky.i`):** full 32-bit C2P pipeline for `FULL_RES` (`320×256 AGA`), 24-bit 8-bank AGA palette fader & mood tinting (`BPLCON3`), mouse (`$DFF00A` + LMB) & multi-button gamepad (`$DFF016`) support, and 360° flight controller with wing bank and ground collision floor protection.

## [v1.14.5] - 2026-11-25
- **3D Voxel Space Terrain & Volumetric Clouds (`engine/voxel_space.i`):** Y-buffer column raycaster ported from *Aether Falcon: Vanguard* featuring 3 terrain biomes (archipelago, mountain canyon, volcanic citadel) and 16 3D cloud formations.
- **Unified MC68060 WHDLoad Slave (`engine/whdload_slave.s`):** `$0026` flags, **7.5 MB Fast RAM** (`$00780000`), and 32-bit **`CACR = $A0808000`** (*Superscalar*, *Branch Target Cache*, *Instruction/Data Cache*).

## [v1.14.4.2] - 2026-11-24
- **Redesigned `320×256` AGA Title Screen (`F1` in `assets_raw/splash_v114.png` -> `demo_v1/splash_bpl.rle`):** refreshed 256-color Boing Ball title artwork updated for `v1.14.4.2` (`PAL 320x256 + 060 C2P + PHONG`).
- **Fixed Shadow & Mirror Reflection Z-Buffer Hierarchy (`planar_shadow.i`, `mirror_reflect.i`, `ground_grid.i`):** unified 16× depth scaling (`rz << 4`) across planar shadows (`+4`), mirror reflections (`+5`), and water surface (`+8`) with foreshortened reflection geometry across `shadow_ground_y`.
- **96-Star Multi-Layer Parallax Starfield (`draw_256_starfield` in `demo_v1/demo_scenes.i`):** tripled star density across the full `320 px` screen width with 3 parallax speeds and 3 brightness tiers.

## [v1.14.4.1] - 2026-11-24
- **Stock `020` (`standard`, `320×128`) Framing & Water Z-Buffer Fixes:** aligned `DIWSTRT=$3891` / `DIWSTOP=$1CD1`, `DDFSTRT=$0038` / `DDFSTOP=$00D0` (preventing left-edge HUD text clipping) and enabled 16× water Z-buffer precision (`rz << 4`) in `320×128`.
- **Superscalar `MC68060` C2P Pipeline (`-DM68060` in `engine/c2p_chunky.i`):** interleaved `pOEP/sOEP` dual-issue pipeline (`a6 = $0f0f0f0f`) eliminating RAW register stalls with aligned 32-bit Chip RAM writes in `320×256` for the `060` profile.
- **Expanded 3D Heightmap Terrain (`F7` in `engine/terrain_3d.i`):** increased canyon mesh density to `20×16` (`532` triangles in `FULL_RES`) with dynamic Copper sky theme reflections (`1–4`) and animated water shimmer in valley lakes.

## [v1.14.4] - 2026-11-24
- **Full PAL `320×256` 256-Color AGA (`-DFULL_RES`) for `thea1200` and `060` Profiles:** 2× vertical C2P resolution (`81,920 B` Chunky + `163,840 B` 16-bit Z-Buffer, full horizontal framing `DIWSTRT=$2C91` / `DIWSTOP=$2CD1`, `DDFSTRT=$0038` / `DDFSTOP=$00D0` with zero letterboxing) across all 3D meshes, water, reflections, shadows, terrain, lens flare, starfield, and bottom HUD bar (`Y=246`), while retaining fast `320×128` for `standard` (`68EC020` / Android).
- **16× Water Z-Buffer Precision, Horizon Fog & Symmetric Mirror Reflections (`FULL_RES`):** matched water depth scale (`rz << 4`) with 3D mesh rasterizers so objects float cleanly above the water, added distance-based horizon water fog (`214/206` → `204/198` → `196/192`), symmetric reflections across `shadow_ground_y`, and 32-bit row addressing (`add.l`) in `draw_uv_tri` for the full finale hero in `F8`.
- **Full `320×256` Screenshot Gallery (`docs/shot_v1144_*.png`):** added native `THEA1200` full-PAL `320×256` captures to the documentation.

<p>
  <img src="docs/shot_v1144_1.png" width="180" />
  <img src="docs/shot_v1144_2.png" width="180" />
  <img src="docs/shot_v1144_3.png" width="180" />
  <img src="docs/shot_v1144_4.png" width="180" /><br/>
  <img src="docs/shot_v1144_5.png" width="180" />
  <img src="docs/shot_v1144_6.png" width="180" />
  <img src="docs/shot_v1144_7.png" width="180" />
  <img src="docs/shot_v1144_8.png" width="180" />
</p>

## [v1.14.3] - 2026-11-24
- **Three Target Profiles (`--profile standard|thea1200|060`):** dedicated `.lha` and `*_FSUAE.zip` releases for stock A1200 (`020`), THEA1200, and `MC68060` turbo cards, with hybrid WHDLoad + `S/startup-sequence` boot.

## v1.14.3 — Experimental Hi-Res 320x128 (2026-11-24)

<p>
  <img src="docs/shot_v1143_1.png" width="180" />
  <img src="docs/shot_v1143_2.png" width="180" />
  <img src="docs/shot_v1143_3.png" width="180" />
  <img src="docs/shot_v1143_4.png" width="180" /><br/>
  <img src="docs/shot_v1143_5.png" width="180" />
  <img src="docs/shot_v1143_6.png" width="180" />
  <img src="docs/shot_v1143_7.png" width="180" />
  <img src="docs/shot_v1143_8.png" width="180" />
</p>
- **3D Rendering Resolution Upgrade to `320x128` (1x2):** 2x horizontal sharpness across all 3D meshes, waving water, shadows, lens flare, and heightmap terrain with a native 32-bit C2P converter (`32 px/step`) and expanded Chunky (`40 KB`) and Z-Buffer (`80 KB`) buffers.
- **16x Higher Z-Buffer Depth Precision (`sz << 4`):** eliminated depth rounding artifacts on curved Torus segments in the Planetary System (`F4`) and Torus Flythrough (`F5`) scenes.
- **2:1 Aspect Ratio Compensation & Clean Title Screen:** preserved circular 3D particles, wide anamorphic lens flare streaks, balanced terrain heightmap scaling, and crisp title screen typography (`F1`).

## v1.14.2 (2026-11-24)

<p>
  <img src="docs/shot_v114_1.png" width="180" />
  <img src="docs/shot_v114_2.png" width="180" />
  <img src="docs/shot_v114_3.png" width="180" />
  <img src="docs/shot_v114_4.png" width="180" /><br/>
  <img src="docs/shot_v114_5.png" width="180" />
  <img src="docs/shot_v114_6.png" width="180" />
  <img src="docs/shot_v114_7.png" width="180" />
  <img src="docs/shot_v114_8.png" width="180" />
</p>
- **New 3D Effect — Animated UV Textures (`v2_uv_anim_u/v`)**: scrolling energy textures on orbiting satellites in the Planetary System with zero per-pixel scanline overhead.
- **New 3D Effect — Fresnel Rim-Edge Glow**: silhouette edge rim lighting integrated into the Phong + normal map shader.
- **C2P Optimization (`c2p_chunky.i`)**: 32-bit nibble masking (`and.l #$0f0f0f0f`) across all 8 groups in the Chunky-to-Planar converter (boosting performance to 22–25 FPS).
- **Bug Fixes**: eliminated near-plane sawtooth artifacts at the bottom edge of the 3D terrain, fixed shuttle flight angle and twin-nozzle particle trail over the terrain, and isolated static Torus EnvMap from animated satellite UVs.

## v1.14.1
- **Phong Shader with Normal Map (`[P]`):** `tools/gen_phong_lut.py` + `engine/phong_norm_lut.bin` (sharp specular highlights + normal map perturbation).
- **Dynamic Point Light on 3D Terrain (`engine/terrain_3d.i`):** moving light source orbiting the canyon and illuminating slopes in real time.
- **Animated UV Textures (`engine/aura3d_v2.i`):** smooth UV phase shift in `draw_uv_z_tri`.
- **Bilingual HUD & Scene Info Bar (`[H]` / `[L]` / `[I]`):** persistent `H HELP` & `L LANG` badges below FPS counter, help overlay (`H`), `PL <-> ENG` toggle (`L`), HUD visibility (`I`).
- **M68020+ Pipeline Optimization:** 2-pass 32-bit C2P (`c2p_chunky.i`), 14-register `movem.l` buffer clear (`fast_clear.i`), 2048-entry reciprocal LUT replacing `divs.l` (`gen_recip_table.py`), 4 MB WHDLoad ExpMem.

---

## v1.14
- **8-Bitplane AGA Title Splash Screen (`320x256`, 256 colors):** streaming RLE decompression on startup (`F1`).
- **Real-Time Wavy Ocean Water Floor & Planar Mirror Reflections (`M`):** perspective water modulation with 16-bit Z-Buffer sorted object reflections.
- **3D Optical Lens Flare & Corona (`L`):** anamorphic rays and 3 diffraction discs with 16-bit Z-Buffer occlusion + Specular Highlights.
- **3D Heightmap Terrain Flyover (`engine/terrain_3d.i`):** `64x64` procedural mountains & canyons with directional slope shading (`F7`).
- **Multi-Material 576-Tri Space Shuttle (`F3`) & Network Wavefront `.OBJ` Suzanne Bust (`968` tris, `F6`).**
- **Full Live Scene Switcher (`F1`–`F8`, `Tab`) and On-Screen Controls Overlay.**

---

## v1.13
- Full-screen 3D perspective checkered floor with Z-Buffer & M68020 `dbf` loop optimization.
- Multi-material high-poly Space Shuttle (`576` tris) & `1008`-tri Torus/Morphing pipeline.
- PNG to Amiga AGA converter (`tools/png_to_aga.py`) for `64x64` UV textures and 8-bitplane screens.
- Real-time FPS HUD, 3D Planar Shadows, satin chrome reflections, and Z-Fog.

---

## v1.3

<p>
  <img src="docs/shot_v13_1.png" width="180" />
  <img src="docs/shot_v13_2.png" width="180" />
  <img src="docs/shot_v13_3.png" width="180" />
  <img src="docs/shot_v13_4.png" width="180" />
</p>
- **3D Perspective Checkered Floor Plane (`engine/ground_grid.i`):** raycasted ground plane at `Y=62` with full 16-bit Z-Buffer depth sorting, horizon distance shading, and key `G` toggle.
- **High-Polygon 3D Meshes & 2048-Vertex Pipeline (`engine/aura3d_v2.i`, `tools/mesh_conv.py`):** upgraded vertex buffers to 2048 vertices and generated `1008`-triangle Torus/Morph meshes plus a `576`-triangle Space Shuttle.
- **PNG to Amiga AGA Converter (`tools/png_to_aga.py`):** converts `.png` images into `64x64` UV textures, 24-bit 256-color palettes + 16-level `shade_lut_v2.bin`, and raw 8-bitplane (`320x256`) AGA screens.

---

## v1.2
- **Real-Time Native FPS HUD (`engine/hud_fps.i`):** crisp `320x256` bitplane counter (`FPS:XX`) in the top-right corner.
- **3D Planar Shadows (`engine/planar_shadow.i`):** real-time directional light shadow projection onto the ground plane with 16-bit Z-Buffer depth sorting (`C`).
- **Satin Metallic Environment Map (`demo_v1/chrome_tex.bin`):** smooth steel, silver horizon, and warm sandstone reflections across all 3D meshes.

---

## v1.1
- **3D World-Space Particle Trail (`engine/particle_trail.i`):** twin-nozzle shuttle exhaust particle emitter in world space with 16-bit Z-Buffer depth sorting.
- **24-Bit AGA Copper Sky & Horizon Gradient (`engine/copper_sky.i`):** hardware `COLOR00` modulation across 228 PAL lines at **0 CPU cycles** (4 atmospheric themes `1`–`4`).
- **Z-Fog / Depth Cueing (`engine/aura3d_v2.i`):** vertex brightness attenuation based on depth `sz` (`F`).
- **Real-Time Controls (`engine/input_ctrl.i`):** Joystick Port 2 (`JOY1DAT` + Fire) and CIA-A keyboard (`$BFEC01`) with hardware handshake.

---

## v1.0 — Baseline Release

<p>
  <img src="docs/demo_v1_preview.jpg" width="360" />
</p>
- **M68020+ / AGA Architecture:** locked `50.00 Hz PAL` frame pipeline (`wait_vbl`), double-buffered screens, XOR prefix polygon filler (`fill_lut`), and Blitter hardware anti-aliasing (`BLTCON0=$1dfc`).
- **Paula 4CH DMA Audio & WHDLoad Slave v17:** Kickstart-free boot (`ws_KickSize=0`) relocating Hunk segments directly into Fast/Chip RAM.
