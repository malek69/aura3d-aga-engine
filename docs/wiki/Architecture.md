**Nawigacja:** [Strona Główna](Home.md) | [Architektura](Architecture.md) | [Mapa Pamięci](Memory-Map.md) | [AGA & Paula](Hardware-AGA-Paula.md) | [Moduły](Modules.md) | [Stałe & Rejestry](Constants.md) | [Struktura](Structure.md) | [Indeks API](API-Reference.md)

---

# Architektura Silnika Aura3D AGA (`v2.0.5`)

**Aura3D AGA Engine** jest modularnym silnikiem 3D i audio w czystym asemblerze **Motorola M68k (`vasmm68k_mot`)**, zaprojektowanym bez zależności od konkretnych gier i bez narzutu C/C++:

## 1. Niezależny potok 3D (`engine/aura3d_*.i`)
- **`aura3d_v2.i`** — główny plik integrujący moduły podrzędne silnika.
- **`aura3d_scene.i`** — scena 3D niezależna od kamery (`a3d_ents`: `16` encji × `64 B`, flagi `ALIVE/CAPITAL/PLAYER`, masa, promień) oraz transformacja `a3d_scene_local_to_world` (`3×3`).
- **`aura3d_physics.i`** — czysta fizyka 3-osiowa `X/Y/Z` (0% kamery), rozdział odbicia wg masy `A3D_ENT_F_CAPITAL`, 3-sferowa kolizja kadłuba (`r=820`).
- **`aura3d_ai.i`** — generyczne AI walki w przestrzeni 3D niezależne od kamery (`ATTACK_RUN <-> EVADE`, `a3d_atan2_256(-dx, dz)`, LERP `roll /4`, inercja 32-bit).
- **`aura3d_camera.i` & `aura3d_math.i`** — wolna kamera `LookAt` z płaskim horyzontem (`Ry=0`), `a3d_cam_follow_entity`, macierze rotacji `3×3`, `Z_NEAR = 220` i sentinel `$7fff7fff`.
- **`aura3d_clip.i`** — przycinanie trójkątów **Sutherland–Hodgman** przy `A3D_Z_NEAR = 220`.
- **`aura3d_beams.i`** — wiązki energetyczne 3D (`64` kroki interpolacji) z odrzucaniem poza ekranem (`16..623 × 12..468`).
- **`aura3d_mesh.i`, `aura3d_raster.i`, `aura3d_particles.i`, `aura3d_envmap.i`** — rasteryzer UV `64×64`/`128×128`, 16-bitowy Z-Buffer (`614 400 B`), oświetlenie kierunkowe (`aura3d_calc_cam_sun`), hierarchiczne pod-obiekty (`draw_subobject_v2`), cząsteczki 3D i odbicia środowiskowe.

## 2. Warstwa sprzętowa AGA, C2P & IPC
- **`gfx_engine.i` & `copper_sky.i`** — bare-metal AGA `640×480` (256 kol., własna copperlista `bm_copper`, 8 banków `BPLCON3`, podwójne buforowanie `bm_bpl0`/`bm_bpl1`, sprzętowy `VPOSR` `wait_vbl`).
- **`c2p_chunky.i` & `fast_clear.i`** — 1-przebiegowy 32-bitowy C2P Miki Kalmsa (`c2p1x1_8_c5`: `307 200 B` Chunky → 8 bitplanów AGA) oraz szybkie czyszczenie `clear_chunky` / `clear_zbuffer_v2` (`movem.l`).
- **`engine_ipc.i` (`ABI v2.0`) & `disk_loader.i`** — 64-bajtowy blok IPC współdzielący bufory ekranu i ciągłość muzyki z `vector_engine_unified.i` oraz strumieniowy odczyt pakietów z dysku.
- **`thea1200_hw.i`** — obsługa urządzeń wejściowych USB/DB9 oraz 24-bitowych przejść palety.

## 3. Przepływ klatki 3D
1. `wait_vbl` (sprzętowy `VPOSR`) → odczyt wejścia.
2. Aktualizacja symulacji niezależnie od kamery (`aura3d_ai` → `aura3d_physics` → `aura3d_scene`).
3. Ustawienie kamery obserwatora (`aura3d_camera_lookat` / `a3d_cam_follow_entity`).
4. Czyszczenie `chunky_buf` (`307 200 B`) i `zbuf_3d` (`614 400 B`).
5. Transformacja, clipping `Z_NEAR`, rasteryzacja UV/Z-buffer, wiązki 3D i cząsteczki.
6. Mikser audio `paula14_mix_frame` (deduplikowany po `vbl_tick`).
7. Konwersja `c2p_640x480_to_aga` (`Chunky → 8 bitplanów Chip RAM`) i zamiana buforów `swap_ready`.
