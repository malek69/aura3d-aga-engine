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

---

## Nowości w Silniku `v2.1.0` — Modułowy Potok 3D & Nowy System Dźwiękowy Paula DMA

### 1. Nowe Efekty i Moduły 3D (`engine/aura3d_*.i`)
- **Pełna modularyzacja potoku 3D (5 niezależnych plików):**
  - `engine/aura3d_math.i` — macierze rotacji `3×3`, transformacje 6DoF do układu kamery i rzutowanie perspektywiczne `640×480` z tablicą odwrotności `recip_table_32`.
  - `engine/aura3d_mesh.i` — potok renderowania siatek 3D z 3-krawędziowym przycinaniem *Guard-Band* oraz dwustronnym 16-bitowym Z-Bufferem (`614 400 B`).
  - `engine/aura3d_raster.i` — superskalarny rasteryzer skanlinii UV `128×128` z tablicą cieniowania `shade_lut_v2.bin` na MC68040/060.
  - `engine/aura3d_envmap.i` — *Environment Mapping* i wyrównany pod cache procesora blok `aura_bss`.
  - `engine/aura3d_particles.i` — **nowy moduł 64 cząsteczek 3D** w przestrzeni świata z fizyką ruchu, PRNG i 16-bitowym testem Z-Buffera (iskry przy trafieniach oraz odłamki eksplozji zasłaniane przez kadłuby statków).
- **Prawdziwe oświetlenie kierunkowe 3D z wektora słońca (`aura3d_calc_cam_sun`):** stały wektor słońca w przestrzeni świata transformowany co klatkę do przestrzeni kamery — ściany brył cieniują się spójnie względem źródła światła niezależnie od obrotu kamery.
- **Hierarchiczne pod-obiekty 3D (`draw_subobject_v2`):** niezależnie obracające się radary, pierścienie orbitalne i wieżyczki działowe osadzone na większych okrętach.
- **Pole 128 gwiazd / pyłu kosmicznego 3D (`aura3d_draw_starfield`):** cząstki przestrzeni 3D z testem głębi Z-Buffera dla pełnego poczucia prędkości i rotacji `360°`.

### 2. Nowy Bezprzerwaniowy System Dźwiękowy Paula (`engine/paula_hal.i` + `engine/paula_mixer.i`)
- **Zero konfliktów Level 4 IRQ:** wyeliminowano przerywanie odtwarzania przez przerwania audio podczas operacji AmigaDOS i przełączania ekranów AGA.
- **Kanały `AUD0` i `AUD1` — strumieniowanie muzyki stereo `28 kHz` z synchronizacją sprzętową `INTREQR`:** podwójne buforowanie DMA w Chip RAM (`2 × 8192 B = 292 ms` na półbufor) przełączane sprzętowo na podstawie bitu 7 rejestru `INTREQR` (`$dff01e`) — krystalicznie czysty dźwięk bez szumów i nadpisywania bufora.
- **Kanały `AUD2` i `AUD3` — mikser efektów SFX i priorytetowy kanał głosowy:** obsługa strzałów, rakiet, eksplozji oraz komunikatów głosowych pilota/komputera pokładowego z ochroną przed zagłuszeniem i automatycznym wyciszeniem po zakończeniu próbki.
