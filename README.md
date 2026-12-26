> **Dokumentacja techniczna Wiki:** [docs/wiki/Home.md](docs/wiki/Home.md) | [Architektura](docs/wiki/Architecture.md) | [Moduły](docs/wiki/Modules.md) | [API Reference](docs/wiki/API-Reference.md)

<p align="right"><strong>Polski</strong> | <a href="README_EN.md">English</a> | <a href="CHANGELOG.md">Changelog (PL)</a> | <a href="CHANGELOG_EN.md">Changelog (EN)</a> | <a href="ROADMAP.md">Roadmap (PL)</a> | <a href="ROADMAP_EN.md">Roadmap (EN)</a></p>

<div align="center">
  <img src="docs/logo_v2.png" alt="AURA-3D AGA Engine" width="520" />
  <h1>AURA-3D AGA Engine v2.0.7</h1>
  <p><strong>Bare-metalowy, modułowy silnik 3D AGA dla Commodore Amiga 1200 (MC68020+) oraz THEA1200 — natywne 640×480 Non-Interlaced (256 kolorów, 50 Hz)</strong></p>
  <p>
    <a href="https://github.com/malek69/aura3d-aga-engine/releases/aura3d_demo_v2_AGA_THEA1200.lha">Pobierz demo pokazowe v2.0.3 .LHA (THEA1200 / A1200)</a> &bull;
    <a href="https://github.com/malek69/aura3d-aga-engine/releases/aura3d_demo_v2_AGA_THEA1200_FSUAE.zip">Pobierz demo pokazowe v2.0.3 FS-UAE .ZIP</a> &bull;
    <a href="CHANGELOG.md">Historia Zmian</a>
  </p>
</div>

---

## Techdemo Bitewne `Aura3D Battle Cinematic` (`v2.0.7` — `demo_battle/`)

Nowe filmowe demo bitewne na rdzeniu **`Aura3D v2.0.7`** (`640×480`, 256 kolorów AGA, `50 Hz`, ProTracker `.MOD`):
- **4 ujęcia reżyserskie kamery 3D** (`SPACJA` zmienia ujęcie, `ESC / LPM` wychodzi): `CRUISER FLYBY`, `VIPER CHASE CAM`, `ENEMY CHASE CAM`, `BATTLE PANORAMA`.
- **2 okręty liniowe + 4 myśliwce AI (2v2):** prawdziwe `a3d_ai_step` + `a3d_phys_step`, automatyczny LOD flagowców (`lodm` / `lod1`).
- **Grube, ciągłe wiązki laserowe 3D (`engine/aura3d_beams.i`):** dynamiczne kroki `16..256`, rdzeń `2×2` + otoczka `4×4`, strzał z dziobu (`(tgt - src) · fwd > 0`), salwy burtowe + cząsteczki.
- **Wydajność:** **`10–15 FPS` na fizycznym THEA1200**, **`50 FPS` na PC (Amiberry)**.

| CAM 1/4: Cruiser Flyby | CAM 2/4: Viper Chase Cam | CAM 3/4: Enemy Chase Cam |
| :---: | :---: | :---: |
| <img src="docs/screenshots/aura3d_battle_cruiser_flyby.jpg" width="280"> | <img src="docs/screenshots/aura3d_battle_viper_chase.png" width="280"> | <img src="docs/screenshots/aura3d_battle_enemy_chase.jpg" width="280"> |

---

## Demo Pokazowe Silnika (`v2.0.3` — ostatnia zbudowana paczka demo)

> **Uwaga:** kod silnika w repozytorium jest w wersji **`v2.0.7`** (wszystkie `8` sprite'ów AGA `SPR0`–`SPR7`, naprawa `a3d_atan2_256`/`AUD2`, filmowy `roll ~45°`, bezwładność `asr #5`, bezpiecznik areny, filtr igieł `(0,0)`), natomiast ostatnia skompilowana paczka dema pokazowego pozostaje z wersji **`v2.0.3`**.

Demo prezentuje **natywny tryb AGA `640×480` Non-Interlaced (8 bitplanów = 256 kolorów)**, systemowy HAL (`OpenScreenTagList` + `AllocScreenBuffer`), **16-bitowy Z-Bufor (`614 400 B`)**, mapowanie tekstur `64×64` UV + Environment Mapping, 128 gwiazd 3D z testem głębi Z oraz 4-kanałowe audio ProTracker `.MOD` (`pt_player.i`, 50 Hz VBL).

| 1. Tytanowo-Złoty Węzeł Trefoil 3D | 2. Myśliwiec *Aether Falcon 3D* | 3. Pierścień Reaktora + 2 Rdzenie | 4. Węzeł Trefoil + Orbitujące Rdzenie (Z-Buffer) |
| :---: | :---: | :---: | :---: |
| <img src="docs/v2_showcase_1.png" width="210"> | <img src="docs/v2_showcase_2.png" width="210"> | <img src="docs/v2_showcase_3.png" width="210"> | <img src="docs/v2_showcase_4.png" width="210"> |

### Wymagania i wydajność (stan realny)
- **Platforma docelowa:** **THEA1200**, **Amiga 1200 / 4000 (`MC68040` / `MC68060`)**, **FS-UAE / WinUAE / Amiberry** (`2–4 MB Chip RAM + 8 MB Fast RAM`, AGA, WHDLoad Slave v17).
- **Uwaga o wydajności (`640×480`, 256 kol., `50 Hz`):** w *Astral Frontier: Solaris v2.0.6* na **PC (Amiberry `68020` JIT, identyczny `.cfg`)** osiąga **`25–50 FPS`**, a na **fizycznym THEA1200** (Allwinner H6 + Linux + Amiberry) **`2–5 FPS`** w pełnej bitwie (z `LOD_MID`) oraz do **`12 FPS`** przy samych myśliwcach. Kod silnika jest w 100% czysty pod JIT (`0` zapisywalnych zmiennych w `section code`, zero FPU/040) i gotowy na przyszłe **`Emu68` / `AGAStorm`**.
- **Wyjście z dema:** `LMB` (lewy przycisk myszy) lub `ESC`.

---

## Architektura Silnika Aura3D AGA (`v2.0.6` — aktualny stan `engine/`)

Silnik napisany w czystym asemblerze **Motorola M68k (`vasmm68k_mot`)** bez narzutu C/C++ ani zewnętrznych bibliotek:

### 1. Modułowy Potok 3D (`engine/aura3d_*.i`)
- **`aura3d_v2.i`** — główny plik integrujący potok 3D i moduły podrzędne.
- **`aura3d_scene.i`** — niezależna od kamery scena 3D (`a3d_ents`: `16` encji × `64 B`) oraz transformacja `a3d_scene_local_to_world`.
- **`aura3d_physics.i`** — 3-osiowa fizyka `X/Y/Z` (0% zależności od kamery), masa okrętów `A3D_ENT_F_CAPITAL`, 3-sferowa kolizja kadłuba.
- **`aura3d_ai.i`** — generyczne AI walki w przestrzeni 3D niezależne od kamery.
- **`aura3d_camera.i` & `aura3d_math.i`** — kamera `LookAt` z płaskim horyzontem (`Ry=0`), `a3d_cam_follow_entity`, macierze rotacji `3×3`, `Z_NEAR = 220`, sentinel `$7fff7fff`.
- **`aura3d_clip.i`** — przycinanie trójkątów Sutherland–Hodgman przy `A3D_Z_NEAR = 220`.
- **`aura3d_beams.i`** — wiązki energetyczne 3D z szybkim odrzucaniem poza obszarem ekranu.
- **`aura3d_mesh.i`, `aura3d_raster.i`, `aura3d_particles.i`, `aura3d_envmap.i`** — rasteryzer UV `64×64`/`128×128`, 16-bitowy Z-Buffer (`614 400 B`), oświetlenie kierunkowe (`aura3d_calc_cam_sun`), hierarchiczne pod-obiekty (`draw_subobject_v2`), 64 cząsteczki 3D, 128 gwiazd 3D i odbicia środowiskowe.

### 2. Bezprzerwaniowy Podsystem Audio Paula DMA (`engine/paula_hal.i`, `engine/paula_mixer.i`)
- **Zero konfliktów Level 4 IRQ** podczas operacji AmigaDOS i przełączania ekranów AGA.
- **`AUD0` / `AUD1`:** strumieniowanie muzyki stereo `28 kHz` z podwójnym buforowaniem DMA w Chip RAM (`2 × 8192 B`) sterowane bitami `INTREQR` (`$dff01e`).
- **`AUD2`:** **2-głosowy mikser addytywny SFX** z saturacją `[-127..+127]`.
- **`AUD3`:** priorytetowy kanał głosowy `16 kHz` (`s16be`) z **auto-duckingiem muzyki** (`18 → 10`) podczas odtwarzania głosu.
- Zabezpieczenie przed podwójnym tickiem miksera (`p14_last_vbl`) oraz 2-liniowy odstęp rastra `VHPOSR` przed restartem kanałów DMA.
- *(Uwaga: starsze demo pokazowe `v2.0.3` korzysta z odtwarzacza ProTracker `.MOD` — `pt_player.i`.)*

### 3. Warstwa Sprzętowa AGA, C2P & IPC (`engine/`)
- **`gfx_engine.i` & `thea1200_hw.i`:** systemowy HAL (`OpenScreenTagList` + `AllocScreenBuffer`), podwójne buforowanie VBL, paleta 24-bitowa (`LoadRGB32` / `BPLCON3`), obsługa urządzeń USB/DB9 THEA1200.
- **`c2p_chunky.i` & `fast_clear.i`:** konwerter `c2p_640x480_to_aga` (`307 200 B` Chunky → 8 bitplanów AGA) oraz szybkie czyszczenie buforów (`clear_chunky`, `clear_zbuffer_v2`).
- **`engine_ipc.i` (`ABI v2.0`) & `disk_loader.i`:** współdzielenie buforów ekranu i ciągłości muzyki z silnikiem wektorowym `vector_engine_unified.i` oraz strumieniowy odczyt pakietów z dysku.
- **Pozostałe moduły pomocnicze w `engine/`:** m.in. `paula14_dsp.i`, `pt_player.i`, `hud_fps.i`, `terrain_3d.i`, `voxel_space.i`, `lens_flare.i`, `copper_sky.i`, `whdload_slave.s`.

## Narzędzia Deweloperskie (`tools/`)

- **`tools/gen_aura_showcase.py`** — generator scen pokazowych 3D (Węzeł Trefoil, *Aether Falcon*, Pierścień Reaktora, Rdzenie orbitalne), banku tekstur `64×64`, `shade_lut_v2.bin` i `pal256.bin`.
- **`tools/build_demo.py`** — kompilator (`vasmm68k_mot -m68040`), generator WHDLoad Slave oraz pakowacz archiwów `.lha` i `_FSUAE.zip`.
- **`tools/mesh_conv.py` & `tools/pack_scenes.py`** — konwerter modeli `.obj` i pakowacz zasobów dla `disk_loader.i`.
- **`tools/png_to_aga.py`, `tools/gen_phong_lut.py`, `tools/gen_recip_table.py`, `tools/audio_conv.py`, `tools/mod_synth.py`** — konwertery grafik AGA, generator tablicy `1/x` (16.16) i normalnych Phonga oraz narzędzia audio.

```bash
# Generowanie zasobów i budowa paczek dema pokazowego (.lha + _FSUAE.zip):
python3 tools/gen_aura_showcase.py
python3 tools/build_demo.py --profile thea1200
```

## Wspólne Moduły z `amiga1200-vector-engine`
- **Warstwa Sprzętowa AGA (`640×480`):** `gfx_engine.i`, `c2p_chunky.i`, `fast_clear.i`, `thea1200_hw.i`.
- **IPC & I/O:** `engine_ipc.i` (`ABI v2.0`), `disk_loader.i`.
- **Audio Paula DMA:** `paula_hal.i`, `paula_mixer.i`, `paula14_dsp.i`, `pt_player.i`.
- **Rdzeń wektorowy:** `vector_engine_unified.i`.
