# ROADMAP: AURA-3D AGA Engine

> [English (EN)](ROADMAP_EN.md) | [README (PL)](README.md) | [Changelog (PL)](CHANGELOG.md) | [Wiki](docs/wiki/Home.md)

## Stan obecny (`v2.0.5`) i dystrybucja
- **Rdzeń silnika (`engine/`):** `v2.0.5` — modularny potok 3D AGA `640×480` (256 kol.) + bezprzerwaniowe DMA Paula `AUD0–AUD3`.
- **Demo pokazowe:** pozostaje paczka **`v2.0.3`** (brak nowszego wydania binarnego dema).
- **Budowanie paczek `.lha`:** **wstrzymane** do czasu optymalizacji wydajności `640×480` na fizycznym THEA1200.

## Etapy rozwoju
- [x] **Etap 1 — Potok 3D `640×480` AGA (`aura3d_mesh.i`, `aura3d_raster.i`, `aura3d_envmap.i`, `aura3d_particles.i`):** UV `64×64`/`128×128`, 16-bit Z-Buffer (`614 400 B`), oświetlenie kierunkowe, pod-obiekty 3D.
- [x] **Etap 2 — Bare-Metal AGA & C2P Kalmsa (`gfx_engine.i`, `c2p_chunky.i`, `fast_clear.i`):** `bm_copper`, 8 banków `BPLCON3`, `c2p1x1_8_c5` (`7.0×` szybciej na JIT 040).
- [x] **Etap 3 — Bezprzerwaniowe Audio Paula (`paula_hal.i`, `paula_mixer.i`):** `AUD0/1` muzyka `28 150 Hz` (`32 768 B` Chip RAM), `AUD2` 2-głosowy mikser addytywny SFX z saturacją, `AUD3` głosy `16 kHz` z auto-duckingiem.
- [x] **Etap 4 — Modularny rdzeń niezależny od gry (`v2.0.5`):** `aura3d_scene.i`, `aura3d_physics.i`, `aura3d_ai.i`, `aura3d_camera.i`, `aura3d_clip.i` (Sutherland–Hodgman `Z_NEAR=220`), `aura3d_beams.i`.
- [ ] **Etap 5 — Optymalizacja dla fizycznego THEA1200 (PRIORYTET):** trzymanie wskaźników i licznika `c2p_640x480_to_aga` w rejestrach zamiast w pamięci, dalsze odchudzenie pętli skanlinii `.px_lp`, szybkie strategie `LOD` i profilowanie `clear_zbuffer_v2`.
- [ ] **Etap 6 — Nowa paczka pokazowa silnika:** po osiągnięciu akceptowalnego FPS na prawdziwym THEA1200 (zastąpienie obecnego dema `v2.0.3` i ewentualny powrót do paczek `.lha`).
