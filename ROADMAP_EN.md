# ROADMAP: AURA-3D AGA Engine

> [Polski (PL)](ROADMAP.md) | [README (EN)](README_EN.md) | [Changelog (EN)](CHANGELOG_EN.md) | [Wiki](docs/wiki/Home.md)

## Current State (`v2.0.5`) & Distribution
- **Engine Core (`engine/`):** `v2.0.5` — modular `640×480` AGA (256-color) 3D pipeline + non-IRQ Paula DMA `AUD0–AUD3`.
- **Showcase Demo:** stays on **`v2.0.3`** (no newer demo binary built yet).
- **`.lha` packaging:** **paused** until `640×480` performance on physical THEA1200 is optimized.

## Development Stages
- [x] **Stage 1 — `640×480` AGA 3D Pipeline (`aura3d_mesh.i`, `aura3d_raster.i`, `aura3d_envmap.i`, `aura3d_particles.i`):** `64×64`/`128×128` UV, 16-bit Z-Buffer (`614,400 B`), directional sun lighting, hierarchical 3D sub-objects.
- [x] **Stage 2 — Bare-Metal AGA & Kalms C2P (`gfx_engine.i`, `c2p_chunky.i`, `fast_clear.i`):** `bm_copper`, 8 `BPLCON3` banks, `c2p1x1_8_c5` (`7.0×` faster on JIT 040).
- [x] **Stage 3 — Non-IRQ Paula Audio (`paula_hal.i`, `paula_mixer.i`):** `AUD0/1` `28,150 Hz` music (`32,768 B` Chip RAM), `AUD2` 2-voice additive SFX mixer with saturation, `AUD3` `16 kHz` voiceovers with auto-ducking.
- [x] **Stage 4 — Game-Independent Modular Core (`v2.0.5`):** `aura3d_scene.i`, `aura3d_physics.i`, `aura3d_ai.i`, `aura3d_camera.i`, `aura3d_clip.i` (Sutherland–Hodgman `Z_NEAR=220`), `aura3d_beams.i`.
- [ ] **Stage 5 — Physical THEA1200 Optimization (PRIORITY):** keep `c2p_640x480_to_aga` pointers/counter in registers instead of memory, trim `.px_lp` scanline overhead, tune `LOD` thresholds, and profile `clear_zbuffer_v2`.
- [ ] **Stage 6 — New Engine Showcase Demo:** once real THEA1200 FPS reaches a comfortable target (replacing `v2.0.3` demo and resuming `.lha` builds if needed).
