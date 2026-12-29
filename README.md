> **Dokumentacja techniczna Wiki:** [docs/wiki/Home.md](docs/wiki/Home.md) | [Architektura](docs/wiki/Architecture.md) | [Moduły](docs/wiki/Modules.md) | [API Reference](docs/wiki/API-Reference.md)

<p align="right"><strong>Polski</strong> | <a href="README_EN.md">English</a> | <a href="CHANGELOG.md">Changelog (PL)</a> | <a href="CHANGELOG_EN.md">Changelog (EN)</a> | <a href="ROADMAP.md">Roadmap (PL)</a> | <a href="ROADMAP_EN.md">Roadmap (EN)</a></p>

<div align="center">
  <img src="docs/logo_v2.png" alt="AURA-3D AGA Engine" width="520" />
  <h1>AURA-3D AGA Engine v2.1.0</h1>
  <p><strong>Bare-metalowy, modułowy silnik 3D AGA dla Commodore Amiga 1200 (MC68020+) oraz THEA1200 — natywne 640×480 PAL HIRES LACE (256 kolorów, 50 Hz, BEAMCON0 = $0020)</strong></p>
  <p>
    <a href="https://github.com/malek69/aura3d-aga-engine/releases/tag/v2.1.0"><strong>Pobierz Aura3D v2.1.0 (14-bit Paula &amp; atomowy VBL)</strong></a> &bull;
    <a href="CHANGELOG.md">Historia Zmian</a> &bull;
    <a href="docs/wiki/Home.md">Wiki</a>
  </p>
</div>

---

## Techdemo Bitewne: `Aura3D Battle Cinematic` (`v2.0.9-battle`)

Oficjalne filmowe techdemo prezentujące aktualne możliwości silnika **`Aura3D v2.0.9`** w natywnym trybie **`640×480`, 256 kolorów AGA, `50 Hz` PAL** z muzyką ProTracker `.MOD`:

- **4 ujęcia reżyserskie kamery 3D** (automatyczna zmiana co `6 s`, ręcznie `SPACJA`, wyjście `ESC` / `LPM`):
  1. `CAM 1/4 CRUISER FLYBY` — najazd wzdłuż burty niebieskiego krążownika.
  2. `CAM 2/4 VIPER CHASE CAM` — kamera za ogonem niebieskiego myśliwca AI (`a3d_cam_follow_entity`).
  3. `CAM 3/4 ENEMY CHASE CAM` — przeciwna perspektywa za ogonem czerwonego myśliwca AI.
  4. `CAM 4/4 BATTLE PANORAMA` — szeroka panorama bitwy 2v2 i obu okrętów liniowych.
- **2 okręty liniowe + 4 myśliwce AI (2v2):** niezależne od kamery `a3d_ai_step` i `a3d_phys_step`, automatyczny LOD flagowców (`lodm` / `lod1` powyżej `d6 > 2800`).
- **Grube, ciągłe wiązki laserowe 3D (`engine/aura3d_beams.i`):** dynamiczna liczba kroków `16..256`, świecący rdzeń `2×2` + otoczka `4×4`, strzał wyłącznie z dziobu (`(tgt - src) · fwd > 0`), salwy burtowe oraz cząsteczki 3D.
- **Wydajność:** **`10–15 FPS`** na fizycznym **THEA1200**, **`50 FPS`** na **PC (Amiberry)**.

| CAM 1/4: Cruiser Flyby | CAM 2/4: Viper Chase Cam | CAM 3/4: Enemy Chase Cam |
| :---: | :---: | :---: |
| <img src="docs/screenshots/aura3d_battle_cruiser_flyby.jpg" width="280"> | <img src="docs/screenshots/aura3d_battle_viper_chase.png" width="280"> | <img src="docs/screenshots/aura3d_battle_enemy_chase.jpg" width="280"> |

### Wymagania i paczki (`v2.0.9-battle`)
- **Platforma docelowa:** **THEA1200**, **Amiga 1200 / 4000 (`MC68020` / `MC68040` / `MC68060`)**, **FS-UAE / WinUAE / Amiberry** (`2–4 MB Chip RAM + 8 MB Fast RAM`, AGA, WHDLoad Slave v17).
- **Paczki w [GitHub Releases](https://github.com/malek69/aura3d-aga-engine/releases/tag/v2.0.9-battle)** (uniwersalne — działają na `68020`/`030`/`040`/`060`, **Emu68** i **THEA1200**):
  - `Aura3D_Battle_AGA_THEA1200.zip` — gotowa paczka na pendrive USB (`.hdf` + `.cfg`)
  - `Aura3D_Battle_AGA_FSUAE_WinUAE.zip` — paczka pod **FS-UAE / WinUAE**
  - `Aura3D_Battle_AGA.lha` — paczka WHDLoad dla prawdziwej Amigi / Workbencha
- Kod silnika jest w 100% czysty pod JIT (`0` zapisywalnych zmiennych w `section code`, brak FPU/040) i gotowy na **`Emu68` / `AGAStorm`**.

---

## Architektura Silnika (`v2.1.0` — `engine/`)

Silnik napisany w czystym asemblerze **Motorola M68k (`vasmm68k_mot`)** bez narzutu C/C++ ani zewnętrznych bibliotek:

### 1. Modułowy Potok 3D (`engine/aura3d_*.i`)
- **`aura3d_v2.i`** — główny plik integrujący potok 3D i moduły podrzędne.
- **`aura3d_scene.i`** — niezależna od kamery scena 3D (`a3d_ents`: `16` encji × `64 B`) oraz transformacja `a3d_scene_local_to_world`.
- **`aura3d_physics.i`** — 3-osiowa fizyka `X/Y/Z` (0% zależności od kamery), masa okrętów `A3D_ENT_F_CAPITAL`, kolizje sfera ↔ sfera.
- **`aura3d_ai.i`** — generyczne AI walki w przestrzeni 3D (`ATTACK_RUN ↔ EVADE`, płynny LERP `roll`, bezwładność silników).
- **`aura3d_camera.i` & `aura3d_math.i`** — kamera `LookAt` z płaskim horyzontem (`Ry=0`), `a3d_cam_follow_entity`, macierze rotacji `3×3`, `Z_NEAR = 220`, sentinel `$7fff7fff`.
- **`aura3d_clip.i`** — przycinanie trójkątów Sutherland–Hodgman przy `A3D_Z_NEAR = 220`.
- **`aura3d_beams.i`** — ciągłe wiązki energetyczne 3D z dynamiczną liczbą kroków `16..256`, rdzeniem `2×2`, otoczką `4×4` i odrzucaniem poza ekranem.
- **`aura3d_mesh.i`, `aura3d_raster.i`, `aura3d_particles.i`, `aura3d_envmap.i`** — rasteryzer UV `64×64`/`128×128`, 16-bitowy Z-Buffer (`614 400 B`), oświetlenie kierunkowe (`aura3d_calc_cam_sun`), pod-obiekty (`draw_subobject_v2`), 64 cząsteczki 3D, 128 gwiazd 3D przez `recip_table_32` oraz environment mapping.

### 2. Warstwa Sprzętowa AGA, Sprite'y & C2P (`engine/`)
- **`gfx_engine.i` & `thea1200_hw.i`:** bare-metalowy HAL `640×480` 256 kol. (własna copperlista AGA, podwójne buforowanie VBL, `BPLCON3`), obsługa **wszystkich 8 sprzętowych sprite'ów AGA (`SPR0`–`SPR7`, `50 Hz`)** oraz urządzeń USB/DB9 THEA1200.
- **`c2p_chunky.i` & `fast_clear.i`:** szybki konwerter `c2p_640x480_to_aga` (`307 200 B` Chunky → 8 bitplanów AGA) oraz czyszczenie buforów (`clear_chunky`, `clear_zbuffer_v2`).
- **`engine_ipc.i` (`ABI v2.0`) & `disk_loader.i`:** współdzielenie buforów ekranu i ciągłości muzyki z `vector_engine_unified.i` oraz odczyt pakietów z dysku.

### 3. Audio Paula DMA (`engine/paula_hal.i`, `engine/paula_mixer.i`, `engine/pt_player.i`)
- **`AUD0` / `AUD1`:** strumieniowanie muzyki stereo `28 kHz` z podwójnym buforowaniem DMA (`2 × 8192 B`) sterowane bitami `INTREQR` (`$dff01e`).
- **`AUD2`:** 2-głosowy mikser addytywny SFX z saturacją `[-127..+127]`.
- **`AUD3`:** priorytetowy kanał głosowy `16 kHz` (`s16be`) z auto-duckingiem muzyki (`18 → 10`).
- **`pt_player.i`:** odtwarzacz modułów ProTracker `.MOD` w `50 Hz VBL` (wykorzystywany m.in. w `demo_battle/`).

---

## Budowanie z Źródeł (`tools/`)

```bash
# Buduje Aura3D Battle Cinematic (.lha + _FSUAE.zip + bootowalny .hdf 9 MB):
python3 tools/build_both_demos.py --demo battle --profile all

# Lub pojedynczy profil:
python3 tools/build_both_demos.py --demo battle --profile thea1200
```

Pozostałe narzędzia w `tools/`: `mesh_conv.py`, `pack_scenes.py`, `png_to_aga.py`, `gen_phong_lut.py`, `gen_recip_table.py`, `gen_wiki.py`, `audio_conv.py`, `mod_synth.py`.

---

## Archiwalne Demo Pokazowe (`v2.0.3` — `demo_v1/`)

Wcześniejsze demo z 4 bryłami 3D (*Trefoil Knot*, *Aether Falcon*, *Reactor Ring*, *Orbiting Cores*) pozostaje w repozytorium jako materiał historyczny (`demo_v1/`).

| 1. Węzeł Trefoil 3D | 2. *Aether Falcon 3D* | 3. Pierścień Reaktora | 4. Węzeł + Rdzenie (Z-Buffer) |
| :---: | :---: | :---: | :---: |
| <img src="docs/v2_showcase_1.png" width="210"> | <img src="docs/v2_showcase_2.png" width="210"> | <img src="docs/v2_showcase_3.png" width="210"> | <img src="docs/v2_showcase_4.png" width="210"> |

## Wspólne Moduły z `amiga1200-vector-engine`
- **Warstwa Sprzętowa AGA (`640×480`):** `gfx_engine.i`, `c2p_chunky.i`, `fast_clear.i`, `thea1200_hw.i`.
- **IPC & I/O:** `engine_ipc.i` (`ABI v2.0`), `disk_loader.i`.
- **Audio Paula DMA:** `paula_hal.i`, `paula_mixer.i`, `paula14_dsp.i`, `pt_player.i`.
- **Rdzeń wektorowy:** `vector_engine_unified.i`.
