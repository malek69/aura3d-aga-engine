# Aura 3D AGA Engine (MC68020–060 / AGA 640×480 / THEA1200)

**Aura 3D AGA Engine** to modułowy, w pełni natywny silnik graficzno-dźwiękowy napisany w czystym asemblerze **Motorola M68k** (`vasmm68k_mot`) dla komputerów **Amiga 1200 AGA** oraz konsoli **THEA1200**.

## Architektura Modułowa (`engine/`)
- **Potok 3D (`aura3d_v2.i`):**
  - `aura3d_math.i` — macierze rotacji 3×3, transformacje 6DoF do przestrzeni kamery i rzutowanie perspektywiczne `640×480`.
  - `aura3d_mesh.i` — potok siatek 3D, oświetlenie kierunkowe 3D z wektora słońca (`aura3d_calc_cam_sun`), hierarchiczne pod-obiekty (`draw_subobject_v2` — wieżyczki, radary) oraz pole 128 gwiazd/pyłu 3D z testem Z-Buffera (`aura3d_draw_starfield`).
  - `aura3d_raster.i` — superskalarny rasteryzer skanlinii UV `128×128` z 16-bitowym Z-Bufferem (`614 400 B`).
  - `aura3d_envmap.i` — *Environment Mapping* i stan `aura_bss` wyrównany pod cache MC68040/060.
  - `aura3d_particles.i` — system 64 cząsteczek 3D w przestrzeni świata z 16-bitowym testem Z-Buffera.
- **Podsystem Audio Paula (`paula14_dsp.i`):**
  - `paula_hal.i` — sprzętowy HAL Amiga Paula (4 kanały DMA `28 kHz`, sprzętowe podwójne buforowanie `AUDxLC` bez konfliktów Level 4 IRQ).
  - `paula_mixer.i` — strumieniowanie muzyki stereo z synchronizacją sprzętową `INTREQR` (`8192 B` na półbufor) oraz mikser SFX i priorytetowy kanał głosowy (`AUD2/3`).
- **Warstwa Sprzętowa & I/O:**
  - `gfx_engine.i`, `c2p_chunky.i`, `fast_clear.i`, `thea1200_hw.i`, `engine_ipc.i` (`ABI v2.0`), `disk_loader.i`.

## Aktualizacja Architektury Modułowej (`v2.1.0` — `engine/`)
- **Potok 3D (`aura3d_v2.i`):** rozdzielony na 5 hermetycznych modułów (`aura3d_math.i`, `aura3d_mesh.i`, `aura3d_raster.i`, `aura3d_envmap.i`, `aura3d_particles.i`) z oświetleniem kierunkowym 3D z wektora słońca, polem 128 gwiazd/pyłu 3D (`aura3d_draw_starfield`), hierarchicznymi pod-obiektami (`draw_subobject_v2` — wieżyczki i radary) oraz 64 cząsteczkami 3D z testem Z-Buffera.
- **Podsystem Audio Paula (`paula14_dsp.i`):** rozdzielony na `paula_hal.i` oraz `paula_mixer.i` (bezprzerwaniowe podwójne buforowanie DMA `28 kHz` z synchronizacją sprzętową `INTREQR` na `AUD0/1` i priorytetowym kanałem SFX/głosu na `AUD2/3`).
