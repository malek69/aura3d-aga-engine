> **Dokumentacja techniczna Wiki:** [docs/wiki/Home.md](docs/wiki/Home.md) | [Architektura](docs/wiki/Architecture.md) | [Moduły](docs/wiki/Modules.md) | [API Reference](docs/wiki/API-Reference.md)

<p align="right"><strong>Polski</strong> | <a href="README_EN.md">English</a> | <a href="CHANGELOG.md">Changelog (PL)</a> | <a href="CHANGELOG_EN.md">Changelog (EN)</a></p>

<div align="center">
  <img src="docs/logo_v2.png" alt="AURA-3D AGA Engine" width="520" />
  <h1>AURA-3D AGA Engine v2.0.4</h1>
  <p><strong>Bare-metalowy, zunifikowany silnik 3D AGA dla Commodore Amiga 1200 (MC68040) oraz THEA1200 — natywne 640×480 Non-Interlaced (256 kolorów)</strong></p>
  <p>
    <a href="https://https://github.com/releases/aura3d_demo_v2_AGA_THEA1200.lha">Pobierz v2.0.3 .LHA (THEA1200 / A1200)</a> &bull;
    <a href="https://https://github.com/releases/aura3d_demo_v2_AGA_THEA1200_FSUAE.zip">Pobierz v2.0.3 FS-UAE .ZIP</a> &bull;
    <a href="CHANGELOG.md">Historia Zmian</a>
  </p>
</div>

---

## Pokaz Technologiczny Silnika v2.0.4 (`640×480 Non-Interlaced AGA`)

**Natywny tryb AGA `640×480` Non-Interlaced (8 bitplanów = 256 kolorów)** • **Systemowy HAL (`OpenScreenTagList` + `AllocScreenBuffer`) bez blokowania AmigaDOS** • **16-bitowy Z-Bufor (`614 400 B`)** • **Mapowanie tekstur 64×64 UV + Environment Mapping** • **128 gwiazd 3D z testem głębi Z** • **4-kanałowe audio ProTracker `.MOD` (50 Hz VBL)**

| 1. Tytanowo-Złoty Węzeł Trefoil 3D | 2. Myśliwiec *Aether Falcon 3D* | 3. Pierścień Reaktora + 2 Rdzenie | 4. Węzeł Trefoil + Orbitujące Rdzenie (Z-Buffer) |
| :---: | :---: | :---: | :---: |
| <img src="docs/v2_showcase_1.png" width="210"> | <img src="docs/v2_showcase_2.png" width="210"> | <img src="docs/v2_showcase_3.png" width="210"> | <img src="docs/v2_showcase_4.png" width="210"> |

### Wymagania i Sterowanie (`v2.0.4`)
- **Platforma docelowa:** **THEA1200**, **Amiga 1200 / 4000 z kartą `MC68040` / `MC68060`** oraz **FS-UAE / WinUAE / Amiberry** (`2 MB Chip RAM + 8 MB Fast RAM`, AGA, WHDLoad Slave v17 bez Kickstart ROM).
- **Wyjście:** `LMB` (lewy przycisk myszy) lub `ESC`.

---

## Pełna Architektura i Możliwości Silnika Aura 3D AGA (`v2.0.4` — 16 Modułów M68k)

**Aura 3D AGA Engine** to napisany w 100% od zera w czystym asemblerze **Motorola M68k (`vasmm68k_mot`)** natywny silnik graficzno-dźwiękowy dla komputerów **Amiga 1200/4000 AGA (`MC68040/060`)** oraz konsoli **THEA1200**, pracujący w pełnej rozdzielczości **640×480 Non-Interlaced (256 kolorów)** bez żadnego narzutu C/C++ ani zewnętrznych bibliotek:

### 1. Modułowy Potok Grafiki 3D (`engine/aura3d_*.i`)
- **Rasteryzer UV 128×128 & 16-bitowy Z-Buffer (`aura3d_raster.i`):** superskalarne wypełnianie skanlinii perspektywicznych z obsługą teksturowania `64×64` / `128×128`, tablicą cieniowania `shade_lut_v2.bin` oraz pełnym 16-bitowym buforem głębi (`614 400 B` w Fast RAM), całkowicie eliminującym błędy sortowania brył i przenikanie obiektów.
- **Prawdziwe Oświetlenie Kierunkowe 3D ze Słońca (`aura3d_mesh.i`):** stały wektor źródła światła w przestrzeni świata (`aura3d_calc_cam_sun`) transformowany co klatkę do układu kamery — gwarantuje spójne, realistyczne cieniowanie Lamberta przy pełnym obrocie `360°` w dowolnej osi.
- **Hierarchiczne Pod-obiekty 3D (`draw_subobject_v2` w `aura3d_mesh.i`):** niezależnie obracające się wieżyczki działowe, talerze skanerów i pierścienie radarowe osadzone bezpośrednio na większych okrętach liniowych i stacjach orbitalnych.
- **System 64 Cząsteczek 3D & Pole 128 Gwiazd 3D (`aura3d_particles.i` + `aura3d_mesh.i`):** trójwymiarowe iskry trafień, odłamki eksplozji oraz pył kosmiczny z własnym wektorem ruchu, PRNG i sprzętowo-programowym testem głębi 16-bitowego Z-Buffera.
- **Matematyka 6DoF & Environment Mapping (`aura3d_math.i` + `aura3d_envmap.i`):** macierze rotacji `3×3`, 3-krawędziowe przycinanie *Guard-Band*, odbicia środowiskowe na metalicznych kadłubach oraz wyrównany pod cache procesora `MC68040/060` blok pamięci `aura_bss`.

### 2. Bezprzerwaniowy Podsystem Audio Paula DMA 28 kHz (`engine/paula_hal.i` + `engine/paula_mixer.i`)
- **Zero konfliktów Level 4 IRQ:** wyeliminowano przerwania audio podczas operacji dyskowych AmigaDOS i przełączania ekranów AGA.
- **Kanały `AUD0` i `AUD1` — Strumieniowanie Muzyki Stereo `28 kHz`:** podwójne buforowanie DMA w Chip RAM (`2 × 8192 B = 292 ms` na półbufor) przełączane sprzętowo na podstawie bitu 7 rejestru `INTREQR` (`$dff01e`) — krystalicznie czysty dźwięk bez trzasków ani nadpisywania bufora.
- **Kanały `AUD2` i `AUD3` — Mikser SFX i Priorytetowy Kanał Głosowy:** jednoczesne odtwarzanie efektów broni, eksplozji oraz komunikatów głosowych pilota z automatyczną ochroną przed zagłuszeniem i wyciszeniem po zakończeniu próbki.

### 3. Warstwa Sprzętowa AGA, C2P & Komunikacja IPC (`engine/`)
- **`gfx_engine.i` & `thea1200_hw.i`:** systemowy HAL (`OpenScreenTagList` + `AllocScreenBuffer`), podwójne buforowanie VBL, ładowanie palety 24-bitowej `LoadRGB32` oraz obsługa urządzeń USB/DB9 konsoli THEA1200.
- **`c2p_chunky.i` & `fast_clear.i`:** superskalarny konwerter `c2p_640x480_to_aga` (`307 200 B` Chunky → 8 bitplanów AGA) oraz szybkie czyszczenie buforów w Fast RAM.
- **`engine_ipc.i` (`ABI v2.0`) & `disk_loader.i`:** współdzielenie buforów ekranu i ciągłości muzyki z silnikiem wektorowym `vector_engine_unified.i` oraz strumieniowy odczyt pakietów z dysku.

## Narzędzia Deweloperskie (`tools/`)

- **`tools/gen_aura_showcase.py`** — generator scen pokazowych 3D `v2.0.4` (Węzeł Trefoil, Myśliwiec *Aether Falcon*, Pierścień Reaktora, Rdzenie orbitalne), banku tekstur 64×64, tablicy cieniowania `shade_lut_v2.bin` oraz 24-bitowej palety `pal256.bin`.
- **`tools/build_demo.py`** — kompilator (`vasmm68k_mot -m68040`), generator WHDLoad Slave oraz pakowacz archiwów `.lha` (THEA1200 / Real A1200) i `_FSUAE.zip` (auto-boot `DH0:`).
- **`tools/mesh_conv.py` & `tools/pack_scenes.py`** — konwerter modeli Wavefront `.obj` z Blendera na tablice asemblerowe M68k oraz pakowacz binarnych zasobów dla `disk_loader.i`.
- **`tools/png_to_aga.py`, `tools/gen_phong_lut.py`, `tools/gen_recip_table.py`, `tools/audio_conv.py`, `tools/mod_synth.py`** — konwertery grafik AGA, generator tablicy odwrotności `1/x` (16.16) i normalnych Phonga oraz narzędzia audio PCM / `.MOD`.

```bash
# Generowanie zasobów i budowa paczek v2.0.4 (.lha + _FSUAE.zip):
python3 tools/gen_aura_showcase.py
python3 tools/build_demo.py --profile thea1200
```

---


## Wspólne Moduły z `amiga1200-vector-engine` (`v2.0.4` — Współdzielony HAL, Audio & IPC)
- **Warstwa Sprzętowa AGA (`640×480 Non-Interlaced`):** `gfx_engine.i`, `c2p_chunky.i`, `fast_clear.i`, `thea1200_hw.i`.
- **Komunikacja Międzysilnikowa & I/O:** `engine_ipc.i` (`ABI v2.0` — osadzanie scen wektorowych w 3D ze współdzieleniem ekranu i ciągłością muzyki) oraz `disk_loader.i`.
- **Podsystem Audio Paula DMA (`28 kHz`):** `paula_hal.i`, `paula_mixer.i`, `paula14_dsp.i` (bezprzerwaniowe DMA bez konfliktów Level 4 IRQ).
- **Czysty Rdzeń Wektorowy:** `vector_engine_unified.i` (w 100% niezależny od konkretnych gier).
