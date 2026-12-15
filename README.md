<p align="right"><strong>Polski</strong> | <a href="README_EN.md">English</a> | <a href="CHANGELOG.md">Changelog (PL)</a> | <a href="CHANGELOG_EN.md">Changelog (EN)</a></p>

<div align="center">
  <img src="docs/logo_v2.png" alt="AURA-3D AGA Engine" width="520" />
  <h1>AURA-3D AGA Engine v2.0.0</h1>
  <p><strong>Bare-metalowy, zunifikowany silnik 3D AGA dla Commodore Amiga 1200 (MC68040) oraz THEA1200 — natywne 640×480 Non-Interlaced (256 kolorów)</strong></p>
  <p>
    <a href="https://https://github.com/releases/aura3d_demo_v2_AGA_THEA1200.lha">Pobierz v2.0.0 .LHA (THEA1200 / A1200)</a> &bull;
    <a href="https://https://github.com/releases/aura3d_demo_v2_AGA_THEA1200_FSUAE.zip">Pobierz v2.0.0 FS-UAE .ZIP</a> &bull;
    <a href="CHANGELOG.md">Historia Zmian</a>
  </p>
</div>

---

## Pokaz Technologiczny Silnika v2.0.0 (`640×480 Non-Interlaced AGA`)

**Natywny tryb AGA `640×480` Non-Interlaced (8 bitplanów = 256 kolorów)** • **Systemowy HAL (`OpenScreenTagList` + `AllocScreenBuffer`) bez blokowania AmigaDOS** • **16-bitowy Z-Bufor (`614 400 B`)** • **Mapowanie tekstur 64×64 UV + Environment Mapping** • **128 gwiazd 3D z testem głębi Z** • **4-kanałowe audio ProTracker `.MOD` (50 Hz VBL)**

| 1. Tytanowo-Złoty Węzeł Trefoil 3D | 2. Myśliwiec *Aether Falcon 3D* | 3. Pierścień Reaktora + 2 Rdzenie | 4. Węzeł Trefoil + Orbitujące Rdzenie (Z-Buffer) |
| :---: | :---: | :---: | :---: |
| <img src="docs/v2_showcase_1.png" width="210"> | <img src="docs/v2_showcase_2.png" width="210"> | <img src="docs/v2_showcase_3.png" width="210"> | <img src="docs/v2_showcase_4.png" width="210"> |

### Wymagania i Sterowanie (`v2.0.0`)
- **Platforma docelowa:** **THEA1200**, **Amiga 1200 / 4000 z kartą `MC68040` / `MC68060`** oraz **FS-UAE / WinUAE / Amiberry** (`2 MB Chip RAM + 8 MB Fast RAM`, AGA, WHDLoad Slave v17 bez Kickstart ROM).
- **Wyjście:** `LMB` (lewy przycisk myszy) lub `ESC`.

---

## Unifikacja Rdzenia v2.0.0 (`engine/` — Współdzielony HAL & IPC z `amiga1200-vector-engine`)

Od wersji **`v2.0.0`** oba silniki (`aura3d-aga-engine` oraz [`amiga1200-vector-engine`](https://github.com)) współdzielą **7 identycznych, hermetycznych modułów rdzenia `640×480 Non-Interlaced`**:

- **`engine/aura3d_v2.i`** — główny potok renderowania 3D: transformacje macierzowe 3×3 Euler XYZ, rzutowanie perspektywiczne `640×480` z przycinaniem *Z-near* i *Guard-Band Screen Cull*, rasteryzacja trójkątów z teksturami 64×64 UV, *Environment Mapping*, cieniowanie Phonga (`phong_norm_lut.bin`) oraz 16-bitowy Z-Buffer (`614 400 B`).
- **`engine/gfx_engine.i`** — systemowa warstwa sprzętowa AGA (`sys_takeover` / `sys_restore`) otwierająca ekran `640×480 Non-Interlaced` przez `intuition.library` (`OpenScreenTagList` + `AllocScreenBuffer`), podwójne buforowanie VBL, ładowanie 24-bitowej palety `LoadRGB32` oraz obsługa trybu osadzonego `IPC_F_EMBEDDED`.
- **`engine/c2p_chunky.i` & `engine/fast_clear.i`** — superskalarny konwerter `c2p_640x480_to_aga` (`307 200 B` Chunky → 8 bitplanów AGA) oraz błyskawiczne czyszczenie Fast RAM (`clear_chunky` + `clear_zbuffer_v2`).
- **`engine/engine_ipc.i` (ABI v2.0)** — 64-bajtowy blok komunikacji międzysilnikowej (`CNOP 0,16` pod MC68040) umożliwiający osadzanie przerywników wektorowych `vector_engine_unified.i` (`hp_meshes.i`) w 3D ze współdzieleniem buforów i ciągłością muzyki `.MOD`.
- **`engine/disk_loader.i` & `engine/pt_player.i`** — strumieniowy loader zasobów AmigaDOS oraz 4-kanałowy odtwarzacz modułów ProTracker `.MOD` w przerwaniu VBL 50 Hz.

---

## Narzędzia Deweloperskie (`tools/`)

- **`tools/gen_aura_showcase.py`** — generator scen pokazowych 3D `v2.0.0` (Węzeł Trefoil, Myśliwiec *Aether Falcon*, Pierścień Reaktora, Rdzenie orbitalne), banku tekstur 64×64, tablicy cieniowania `shade_lut_v2.bin` oraz 24-bitowej palety `pal256.bin`.
- **`tools/build_demo.py`** — kompilator (`vasmm68k_mot -m68040`), generator WHDLoad Slave oraz pakowacz archiwów `.lha` (THEA1200 / Real A1200) i `_FSUAE.zip` (auto-boot `DH0:`).
- **`tools/mesh_conv.py` & `tools/pack_scenes.py`** — konwerter modeli Wavefront `.obj` z Blendera na tablice asemblerowe M68k oraz pakowacz binarnych zasobów dla `disk_loader.i`.
- **`tools/png_to_aga.py`, `tools/gen_phong_lut.py`, `tools/gen_recip_table.py`, `tools/audio_conv.py`, `tools/mod_synth.py`** — konwertery grafik AGA, generator tablicy odwrotności `1/x` (16.16) i normalnych Phonga oraz narzędzia audio PCM / `.MOD`.

```bash
# Generowanie zasobów i budowa paczek v2.0.0 (.lha + _FSUAE.zip):
python3 tools/gen_aura_showcase.py
python3 tools/build_demo.py --profile thea1200
```

---

## Archiwalne Dema Pokazowe (Zamrożone Wydania v1.14 – v1.16.1, `320×256 AGA`)

> Poniższe wydania powstały na wcześniejszej generacji potoku (`320×256 PAL`, 8 scen `F1–F8`, Voxel Space) i pozostają dostępne jako zamrożone archiwa historyczne:

- **Wydanie archiwalne v1.16.1 (`320×256 AGA`):** [Pobierz .LHA](https://https://github.com/aura3d_demo_v2_AGA_THEA1200.lha) &bull; [Pobierz FS-UAE .ZIP](https://https://github.com/aura3d_demo_v2_AGA_THEA1200_FSUAE.zip) &bull; [Pobierz .ADF](https://https://github.com/aura3d_demo_v1.16.1_AGA.adf) &bull; [Źródła v1.16.1 .ZIP](https://https://github.com/aura3d-aga-engine-v1.16.1-src.zip)

<table>
  <tr>
    <td align="center"><img src="docs/shot_v1144_1.png" width="210" /><br/><sub><b>1. Plansza Startowa AGA</b> (RLE)</sub></td>
    <td align="center"><img src="docs/shot_v1144_2.png" width="210" /><br/><sub><b>2. Vertex Morphing</b> (1008 tris)</sub></td>
    <td align="center"><img src="docs/shot_v1144_3.png" width="210" /><br/><sub><b>3. Wahadłowiec + Flara 3D</b></sub></td>
    <td align="center"><img src="docs/shot_v1144_4.png" width="210" /><br/><sub><b>4. System Planetarny</b> (Chrom)</sub></td>
  </tr>
  <tr>
    <td align="center"><img src="docs/shot_v1144_5.png" width="210" /><br/><sub><b>5. Przelot przez Torus</b> (6DOF)</sub></td>
    <td align="center"><img src="docs/shot_v1144_6.png" width="210" /><br/><sub><b>6. Model .OBJ Suzanne</b> (968 tris)</sub></td>
    <td align="center"><img src="docs/shot_v1144_7.png" width="210" /><br/><sub><b>7. Teren 3D Heightmap</b></sub></td>
    <td align="center"><img src="docs/shot_v1144_8.png" width="210" /><br/><sub><b>8. Finał 3D &amp; Orbita</b></sub></td>
  </tr>
</table>

---

## Nowości w Silniku `v2.1.0` — Modułowy Potok 3D & Nowy System Dźwiękowy Paula DMA

### 1. Nowe Efekty i Moduły 3D (`engine/aura3d_*.i`)
- **Pełna modularyzacja potoku 3D (5 niezależnych plików):** `aura3d_math.i`, `aura3d_mesh.i`, `aura3d_raster.i`, `aura3d_envmap.i` oraz `aura3d_particles.i`.
- **Oświetlenie kierunkowe 3D z wektora słońca (`aura3d_calc_cam_sun`):** stały wektor słońca w przestrzeni świata transformowany co klatkę do przestrzeni kamery.
- **Hierarchiczne pod-obiekty 3D (`draw_subobject_v2`):** niezależnie obracające się wieżyczki działowe i pierścienie radarowe osadzone na większych okrętach.
- **Pole 128 gwiazd / pyłu kosmicznego 3D (`aura3d_draw_starfield`)** oraz **system 64 cząsteczek 3D (`aura3d_particles.i`)** z 16-bitowym testem Z-Buffera.

### 2. Nowy Bezprzerwaniowy System Dźwiękowy Paula (`engine/paula_hal.i` + `engine/paula_mixer.i`)
- **Zero konfliktów Level 4 IRQ:** wyeliminowano przerywanie odtwarzania przez przerwania audio podczas operacji AmigaDOS i przełączania ekranów AGA.
- **Muzyka stereo `28 kHz` (`AUD0/1`) z synchronizacją sprzętową `INTREQR` (`8192 B` na półbufor)** oraz **kanały SFX i priorytetowy głos pilota (`AUD2/3`)** z automatycznym wyciszeniem po zakończeniu próbki.
