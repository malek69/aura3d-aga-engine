<p align="right"><strong>Polski</strong> | <a href="README_EN.md">English</a> | <a href="CHANGELOG.md">Changelog (PL)</a> | <a href="CHANGELOG_EN.md">Changelog (EN)</a></p>

<div align="center">
  <img src="docs/logo_v2.png" alt="AURA-3D AGA Engine" width="520" />
  <h1>AURA-3D AGA Engine v2.0.3</h1>
  <p><strong>Bare-metalowy, zunifikowany silnik 3D AGA dla Commodore Amiga 1200 (MC68040) oraz THEA1200 — natywne 640×480 Non-Interlaced (256 kolorów)</strong></p>
  <p>
    <a href="https://https://github.com/releases/aura3d_demo_v2_AGA_THEA1200.lha">Pobierz v2.0.3 .LHA (THEA1200 / A1200)</a> &bull;
    <a href="https://https://github.com/releases/aura3d_demo_v2_AGA_THEA1200_FSUAE.zip">Pobierz v2.0.3 FS-UAE .ZIP</a> &bull;
    <a href="CHANGELOG.md">Historia Zmian</a>
  </p>
</div>

---

## Pokaz Technologiczny Silnika v2.0.3 (`640×480 Non-Interlaced AGA`)

**Natywny tryb AGA `640×480` Non-Interlaced (8 bitplanów = 256 kolorów)** • **Systemowy HAL (`OpenScreenTagList` + `AllocScreenBuffer`) bez blokowania AmigaDOS** • **16-bitowy Z-Bufor (`614 400 B`)** • **Mapowanie tekstur 64×64 UV + Environment Mapping** • **128 gwiazd 3D z testem głębi Z** • **4-kanałowe audio ProTracker `.MOD` (50 Hz VBL)**

| 1. Tytanowo-Złoty Węzeł Trefoil 3D | 2. Myśliwiec *Aether Falcon 3D* | 3. Pierścień Reaktora + 2 Rdzenie | 4. Węzeł Trefoil + Orbitujące Rdzenie (Z-Buffer) |
| :---: | :---: | :---: | :---: |
| <img src="docs/v2_showcase_1.png" width="210"> | <img src="docs/v2_showcase_2.png" width="210"> | <img src="docs/v2_showcase_3.png" width="210"> | <img src="docs/v2_showcase_4.png" width="210"> |

### Wymagania i Sterowanie (`v2.0.3`)
- **Platforma docelowa:** **THEA1200**, **Amiga 1200 / 4000 z kartą `MC68040` / `MC68060`** oraz **FS-UAE / WinUAE / Amiberry** (`2 MB Chip RAM + 8 MB Fast RAM`, AGA, WHDLoad Slave v17 bez Kickstart ROM).
- **Wyjście:** `LMB` (lewy przycisk myszy) lub `ESC`.

---

## Pełna Architektura Silnika Aura 3D AGA (`v2.0.3` — 16 Modułów M68k)
- **Potok 3D (`aura3d_v2.i`):** `aura3d_math.i` (macierze 3×3, rzutowanie `640×480`), `aura3d_mesh.i` (siatki, oświetlenie kierunkowe 3D ze słońca, pod-obiekty `draw_subobject_v2`, pole 128 gwiazd 3D), `aura3d_raster.i` (skanlinie UV + 16-bit Z-Buffer), `aura3d_envmap.i` (odbicia) oraz `aura3d_particles.i` (64 cząsteczki 3D).
- **Audio Paula DMA (`paula14_dsp.i`):** `paula_hal.i` + `paula_mixer.i` (bezprzerwaniowe DMA `28 kHz`, muzyka `AUD0/1` z `INTREQR`, SFX i głos `AUD2/3`).
- **Sprzęt AGA & I/O:** `gfx_engine.i`, `c2p_chunky.i`, `fast_clear.i`, `thea1200_hw.i`, `engine_ipc.i` (`ABI v2.0`), `disk_loader.i`, `vector_engine_unified.i`.

## Narzędzia Deweloperskie (`tools/`)

- **`tools/gen_aura_showcase.py`** — generator scen pokazowych 3D `v2.0.3` (Węzeł Trefoil, Myśliwiec *Aether Falcon*, Pierścień Reaktora, Rdzenie orbitalne), banku tekstur 64×64, tablicy cieniowania `shade_lut_v2.bin` oraz 24-bitowej palety `pal256.bin`.
- **`tools/build_demo.py`** — kompilator (`vasmm68k_mot -m68040`), generator WHDLoad Slave oraz pakowacz archiwów `.lha` (THEA1200 / Real A1200) i `_FSUAE.zip` (auto-boot `DH0:`).
- **`tools/mesh_conv.py` & `tools/pack_scenes.py`** — konwerter modeli Wavefront `.obj` z Blendera na tablice asemblerowe M68k oraz pakowacz binarnych zasobów dla `disk_loader.i`.
- **`tools/png_to_aga.py`, `tools/gen_phong_lut.py`, `tools/gen_recip_table.py`, `tools/audio_conv.py`, `tools/mod_synth.py`** — konwertery grafik AGA, generator tablicy odwrotności `1/x` (16.16) i normalnych Phonga oraz narzędzia audio PCM / `.MOD`.

```bash
# Generowanie zasobów i budowa paczek v2.0.3 (.lha + _FSUAE.zip):
python3 tools/gen_aura_showcase.py
python3 tools/build_demo.py --profile thea1200
```

---


## Wspólne Moduły z `amiga1200-vector-engine` (`v2.0.3` — Współdzielony HAL, Audio & IPC)
- **Warstwa Sprzętowa AGA (`640×480 Non-Interlaced`):** `gfx_engine.i`, `c2p_chunky.i`, `fast_clear.i`, `thea1200_hw.i`.
- **Komunikacja Międzysilnikowa & I/O:** `engine_ipc.i` (`ABI v2.0` — osadzanie scen wektorowych w 3D ze współdzieleniem ekranu i ciągłością muzyki) oraz `disk_loader.i`.
- **Podsystem Audio Paula DMA (`28 kHz`):** `paula_hal.i`, `paula_mixer.i`, `paula14_dsp.i` (bezprzerwaniowe DMA bez konfliktów Level 4 IRQ).
- **Czysty Rdzeń Wektorowy:** `vector_engine_unified.i` (w 100% niezależny od konkretnych gier).
