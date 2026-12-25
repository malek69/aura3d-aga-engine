> **Technical Wiki Documentation:** [docs/wiki/Home.md](docs/wiki/Home.md) | [Architecture](docs/wiki/Architecture.md) | [Modules](docs/wiki/Modules.md) | [API Reference](docs/wiki/API-Reference.md)

<p align="right"><a href="README.md">Polski</a> | <strong>English</strong> | <a href="CHANGELOG.md">Changelog (PL)</a> | <a href="CHANGELOG_EN.md">Changelog (EN)</a></p>

<div align="center">
  <img src="docs/logo_v2.png" alt="AURA-3D AGA Engine" width="520" />
  <h1>AURA-3D AGA Engine v2.0.3</h1>
  <p><strong>Bare-metal, unified 3D AGA engine for Commodore Amiga 1200 (MC68040) and THEA1200 — native 640×480 Non-Interlaced (256 colors)</strong></p>
  <p>
    <a href="https://https://github.com/releases/aura3d_demo_v2_AGA_THEA1200.lha">Download v2.0.3 .LHA (THEA1200 / A1200)</a> &bull;
    <a href="https://https://github.com/releases/aura3d_demo_v2_AGA_THEA1200_FSUAE.zip">Download v2.0.3 FS-UAE .ZIP</a> &bull;
    <a href="CHANGELOG_EN.md">Changelog</a>
  </p>
</div>

---

## v2.0.3 Engine Tech Showcase (`640×480 Non-Interlaced AGA`)

**Native AGA `640×480` Non-Interlaced (8 bitplanes = 256 colors)** • **System-friendly HAL (`OpenScreenTagList` + `AllocScreenBuffer`) without locking AmigaDOS** • **16-bit Z-Buffer (`614,400 B`)** • **64×64 UV Texture Mapping + Environment Mapping** • **128 Z-tested 3D Stars** • **4-Channel ProTracker `.MOD` Audio (50 Hz VBL)**

| 1. Titanium-Gold Trefoil Knot 3D | 2. *Aether Falcon 3D* Starfighter | 3. Reactor Ring + 2 Orbiting Cores | 4. Trefoil Knot + Orbiting Cores (Z-Buffer) |
| :---: | :---: | :---: | :---: |
| <img src="docs/v2_showcase_1.png" width="210"> | <img src="docs/v2_showcase_2.png" width="210"> | <img src="docs/v2_showcase_3.png" width="210"> | <img src="docs/v2_showcase_4.png" width="210"> |

### Requirements & Controls (`v2.0.3`)
- **Target Hardware:** **THEA1200**, **Amiga 1200 / 4000 with `MC68040` / `MC68060` accelerator**, and **FS-UAE / WinUAE / Amiberry** (`2 MB Chip RAM + 8 MB Fast RAM`, AGA, WHDLoad Slave v17 without Kickstart ROM).
- **Exit:** `LMB` (left mouse button) or `ESC`.

---

## v2.0.3 Core Unification (`engine/` — Shared HAL & IPC with `amiga1200-vector-engine`)

Starting with **`v2.0.3`**, both engines (`aura3d-aga-engine` and [`amiga1200-vector-engine`](https://github.com)) share **7 identical, modular `640×480 Non-Interlaced` core files**:

- **`engine/aura3d_v2.i`** — main 3D rendering pipeline: 3×3 Euler XYZ matrix math, `640×480` perspective projection with *Z-near* clipping & *Guard-Band Screen Cull*, 64×64 UV texture triangle rasterizer, *Environment Mapping*, Phong shading (`phong_norm_lut.bin`), and 16-bit Z-Buffer (`614,400 B`).
- **`engine/gfx_engine.i`** — AGA Hardware Abstraction Layer (`sys_takeover` / `sys_restore`) opening a `640×480 Non-Interlaced` screen via `intuition.library` (`OpenScreenTagList` + `AllocScreenBuffer`), VBL double-buffering, 24-bit `LoadRGB32` palette loading, and `IPC_F_EMBEDDED` mode.
- **`engine/c2p_chunky.i` & `engine/fast_clear.i`** — superscalar `c2p_640x480_to_aga` converter (`307,200 B` Chunky → 8 AGA bitplanes) and Fast RAM burst clearing (`clear_chunky` + `clear_zbuffer_v2`).
- **`engine/engine_ipc.i` (ABI v2.0)** — 64-byte cache-aligned (`CNOP 0,16` for MC68040) inter-engine IPC block for embedding `vector_engine_unified.i` (`hp_meshes.i`) 3D cutscenes with shared buffers and continuous `.MOD` playback.
- **`engine/disk_loader.i` & `engine/pt_player.i`** — AmigaDOS streaming asset loader and 4-channel ProTracker `.MOD` player in 50 Hz VBL interrupt.

---

## Developer Tools (`tools/`)

- **`tools/gen_aura_showcase.py`** — generates the v2.0.3 3D showcase meshes (Trefoil Knot, *Aether Falcon*, Reactor Ring, Orbiting Cores), 64×64 texture bank, `shade_lut_v2.bin`, and 24-bit `pal256.bin`.
- **`tools/build_demo.py`** — M68040 assembler driver (`vasmm68k_mot`), WHDLoad Slave builder, and `.lha` (THEA1200 / Real A1200) + `_FSUAE.zip` (auto-boot `DH0:`) packager.
- **`tools/mesh_conv.py` & `tools/pack_scenes.py`** — Wavefront `.obj` converter and binary asset packer for `disk_loader.i`.
- **`tools/png_to_aga.py`, `tools/gen_phong_lut.py`, `tools/gen_recip_table.py`, `tools/audio_conv.py`, `tools/mod_synth.py`** — AGA graphics converters, 16.16 reciprocal & Phong normal LUT generators, and PCM / `.MOD` audio tools.

---

