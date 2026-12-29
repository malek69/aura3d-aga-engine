# Historia Zmian — AURA-3D AGA Engine

> [English (EN)](CHANGELOG_EN.md) | [README (PL)](README.md) | [Wiki](docs/wiki/Home.md)

Chronologiczny rejestr rozwoju silnika **AURA-3D AGA Engine** dla Commodore Amiga 1200 (M68020+ / AGA / 256 kolorów) oraz konsoli THEA1200.

---

## [v2.1.0] — 2026-12-29 (Prawdziwy Mikser `14-bit` Paula `28 150 Hz`, Atomowy `wait_vbl`, `-136,7 KB` Chip RAM)

- **Nowy programowy mikser `14-bit` Paula (`engine/paula_hal.i`, `engine/paula_mixer.i`):** parowanie `AUD0+AUD3` (L) i `AUD1+AUD2` (P) (`vol=64+1`, `DMACON=$820f`, `28 150 Hz`), miksowanie muzyki + 2× SFX `16-bit BE` + głosu `16 kHz → 28 150 Hz` (`16.16`), oszczędność `-136,7 KB` Chip RAM (`chip_mod = 16 514 B`).
- **Atomowy `wait_vbl` (`engine/gfx_engine.i`):** podmiana `bm_bpl0 ↔ bm_bpl1` przeniesiona po wejściu w VBL (`VPOSR`).
- **Ujednolicenie trybu ekranu w dokumentacji (`README.md`, `Wiki`):** poprawiono nieaktualne wzmianki `Non-Interlaced` / `31 kHz` na faktycznie używany **`640×480 PAL HIRES LACE` (`BEAMCON0 = $0020`, `LOF` w VBL)** — pewny start na czystym Kickstart 3.1 i THEA1200 bez `DEVS:Monitors/Multiscan`.

## [v2.0.9-battle] — 2026-12-28 (`Aura3D Battle Cinematic`: **śr. `17 FPS` THEA1200** / **`50 FPS` Amiberry**, `LODM`, Bloki `2×2`, `pt_ready`)

### Wyniki na fizycznym THEA1200 (`640×480`, 256 kolorów AGA, `50 Hz` PAL)
- **Z `9–12 FPS` → średnio `17 FPS`** (chwilowe spadki do `10 FPS` w 2 ujęciach), pełne **`50 FPS`** w Amiberry 8.6.1.
- **W `fs-uae` (`68040 JIT`):** nowy build `10–12 FPS` vs stary `v2.0.8` (`08–10 FPS`).

### Co się zmieniło
- **Matematyka (`engine/aura3d_math.i`):** zero stosu w `.tp_lp` (`a4/a5/a6` z bezpiecznym `movem.l d0-d7/a0-a6`), wcześniejszy test `Z_NEAR` (`rz >= 220`), zero `divs.w`/`divs.l` dla `rz = 220..8190` (`recip_table_32` + `rz >> 2`).
- **Potok trójkątów (`engine/aura3d_mesh.i`):** usunięte `6× muls.w` oświetlenia i martwe `aura3d_calc_cam_sun`, przywrócone `lea v2_tri_pkt,a4`, odchudzone testy wycinania (zostaje `Z-near` + `unsigned guard-band [-64..703]×[-64..447]` + `guard (0,0)`).
- **Rasteryzator (`engine/aura3d_raster.i`):** rysowanie dalekich obiektów blokami **`2×2`** z teksturą UV (`sz0 >= 12000`, `rz >= 3000`), `lea recip_table_32,a6` przed pętlą `.span_y`, zsynchronizowane `a3d_clip_ymax`, bezpieczne `tst.w v2_uv_anim_u/v`.
- **Modele i `LOD` (`demo_battle/main.s`):**
  - usunięte dziurawe **`fs2_mara_lod1`** (`94` tr., `37%` otwartych krawędzi = „prostokąt z dziurą”);
  - pełne 3 poziomy dla myśliwców z nowym `LODM`: **`LOD0`** (`<= 2200`), **`LODM`** (`330–336` tr., `> 2200` / `<= 5500`), **`LOD1`** (`> 5500` dla `fs2_hercules`);
  - próg `LODM → LOD1` dużych okrętów obniżony z `7500` na **`5000`**.
- **Stabilność audio (`engine/pt_player.i`):** dodany bezpiecznik **`pt_ready`** blokujący `pt_music` w przerwaniu `50 Hz VBL` do czasu zakończenia `pt_init` (wyścig z `AddIntServer`).

### Rozterki i wnioski techniczne
- **Nie włączać jednostronnego backface cullingu** na siatkach *non-manifold* — zostaje dwustronny Z-Buffer (zero dziur).
- **Ścieżka `.flat_span_y` wyłączona (`a3d_flat_dist = 32767`)** oraz zamiana `tst.l v2_uv_anim_u` na `tst.w` wyeliminowały ciche resety (ucinaną muzykę i mignięcie czarnym).
- **`fs2_mara_lod1` vs `fs2_mara_lodm`:** skok `852 → 94` tr. psuł sylwetkę na każdym dystansie; dopiero średnia siatka `330` tr. + bloki `2×2` w tle dały jednocześnie ładny wygląd i średnio **`17 FPS`**.

---

## [v2.0.8-battle] — 2026-12-27 (`Aura3D Battle Cinematic`: **`9–12 FPS` THEA1200** / `50 FPS` PC, Okno `384` Linii, Klawiatura CIA-A)
- **Wydajność okna letterbox `y = 48..431` (`384` linii, `-20%`):** nowe `clear_chunky_win`, `clear_zbuf_win` (`engine/fast_clear.i`) oraz `c2p_win_384_to_aga` (`engine/c2p_chunky.i`). Pełne `480` linii przerabiane tylko przy starcie, aktualizacji `FPS` lub zmianie ujęcia.
- **Pewna klawiatura Amigi (`SPACJA` / `ESC`):** bezpośredni odczyt `$bfec01` + `demo_last_sdr` + sprzętowy ACK trwający **2 linie rastra (`$dff006`)** w `vbl_poll_kbd_lmb`.
- **Pełne modele okrętów liniowych:** podniesiony próg `LODM -> LOD1` na **`7500`** (`321` / `389` wierzchołków zamiast monolitu `89/96`).
- **Wiązki, cząsteczki i bitwa:** przycinanie wiązek 3D do ekranu (`engine/aura3d_beams.i`), smukłe lasery myśliwców (`a3d_beam_thin = 1`) vs grube działa `CAPITAL` `4×4`, wzajemny ogień myśliwców (`Slot 0 ↔ Slot 2`) i ognista torpeda szturmowca (`Slot 3 → Slot 4`) sterowane licznikiem klatek `demo_frame_cnt`, krótkie błyski trafień (`engine/aura3d_particles.i`).

---

## [v2.0.7] — 2026-12-26 (8 Sprite'ów AGA `SPR0..7`, Naprawa `a3d_atan2_256` & `AUD2`, Filmowy `roll ~45°`, Szybszy Rasteryzator)
- **Pełna obsługa wszystkich 8 sprzętowych sprite'ów AGA (`SPR0`–`SPR7`, `50 Hz`, `BPLCON4=$00ff`)** w `engine/gfx_engine.i`: `bm_update_sprites`, watchdog `spr_hud_timeout`, celownik (`SPR0`), hit marker (`SPR1`), `LOCK` (`SPR2`), strzałki `← → ↑ ↓` (`SPR3`–`SPR6`) i pulsacyjny `ALERT` (`SPR7`).
- **Krytyczna naprawa rejestrów `a3d_atan2_256`:** oba wywołania w `engine/aura3d_ai.i` i `engine/aura3d_math.i` przekazują już właściwe **`(d1=dx, d3=dz)`** (koniec lotu wszystkich statków po skosie `45°` i błędnego `cam_yaw`).
- **Naprawa zaniku dźwięku SFX na `AUD2` (`engine/paula_mixer.i`):** usunięta blokada `p14_sfx_running`, dzięki czemu po 1. strzale `AUD2` zawsze restartuje DMA na `p14_sfx_b0` zamiast zostawać na ciszy `p14_zero_b0`.
- **Fizyka AI 3D (`engine/aura3d_ai.i`):** łukowe odejście `EVADE` (wektor prostopadły), bezwładność silników **`asr.l #5`**, filmowy przechył skrzydeł **`~45°`** (`roll LERP /8`), ciężki stabilny kurs dla `CAPITAL` (zero obracania się jak na karuzeli) oraz bezpiecznik areny (`±9500`, `Z: -3500..14500`).
- **Optymalizacje i jakość renderu:**
  - `engine/aura3d_mesh.i`: dynamiczny błysk eksplozji **`a3d_flash_boost`**, `aura3d_draw_starfield` przez **`recip_table_32`** (zero `divs.l d2` i `mulu.w #640`), zaostrzony filtr igieł **`180 × 180 px`** + odrzucenie zdegenerowanych wierzchołków **`(0, 0)`**;
  - `engine/aura3d_envmap.i`: usunięte **`7× mulu.w #6,d0`** (skalowane indeksowanie `68020` `lea (a1,d0.w*2)` + `2× add.w` + `adda.w`).

---

## [v2.0.6] — 2026-12-26 (100% JIT-Clean `section code`, Turbo Rasterizer & Hardware `hw_vbl_cnt`)
- **Pełna czystość `section code` pod JIT (zero zapisywalnych zmiennych w `code`, zero FPU/68040):** przeniesiono gorące zmienne w `c2p_chunky.i`, `gfx_engine.i`, `engine3d_core.i`, `aura3d_envmap.i`, `particle_trail.i`, `engine_ipc.i`, `hud_fps.i` i `copper_sky.i` do `data_p`/`bss_p`.
- **Sprzętowy licznik `hw_vbl_cnt` (`50 Hz INTB_VERTB`)** w `engine/gfx_engine.i`.
- **Przyspieszenie rasteryzatora i czyszczenia:**
  - `flat-shaded textured` + `unroll 4×` (`A3D_FLAT_PX`) w `draw_uv_gouraud_z_tri` (`engine/aura3d_envmap.i`).
  - `scan_gouraud_edge` bez `mulu.w #40` i clippingu w pętli, kroki w rejestrach `d0/a0/a1/a2`.
  - `draw_mesh_v2` bez `3× mulu.w #6` (`engine/aura3d_mesh.i`) oraz usunięte `mulu.w #40/#640` i `divs.w #3`.
  - `12-reg movem.l` w `clear_chunky` i `clear_zbuffer_v2` (`engine/fast_clear.i`).
- **Gotowość pod `Emu68` / `AGAStorm`** (czysty bare-metal `M68020` integer + AGA `640×480` 256 kol. `50 Hz`).

---

## [v2.0.5] — 2026-12-26 (Modularny Rdzeń 3D, Wolna Kamera LookAt & Dual-Bus Audio 2-Głosowe)
- **Nowe, w 100% niezależne moduły silnika (`engine/aura3d_v2.i`, 0% zależności od gry i kamery):**
  - `engine/aura3d_scene.i`: generyczny rejestr bytów 3D (`a3d_ents`, `16 × 64 B`, masa, promień, flagi `ALIVE/CAPITAL/PLAYER`) + `a3d_scene_local_to_world` (pełna transformacja macierzą `3×3` dla luf, szyb i dysz).
  - `engine/aura3d_physics.i`: czysta fizyka ciał sztywnych w 3 osiach `X/Y/Z` (0% kamery), rozdział odbicia wg masy `A3D_ENT_F_CAPITAL` i dopasowanie 3-sferowe (`r=820`) dla długich okrętów liniowych.
  - `engine/aura3d_ai.i`: niezależny steering 3D (`ATTACK_RUN <-> EVADE`, `a3d_atan2_256(-dx, dz)`, LERP `roll /4`, łagodna krzywa skrętu `asr #4`, wysokie odejście `±680`, inercja 32-bit).
  - `engine/aura3d_camera.i`: wolna kamera-obserwator (`a3d_cam_look_at_pos` z płaskim horyzontem `Ry=0` + synchronizacja skyboxa 360° oraz `a3d_cam_follow_entity`).
  - `engine/aura3d_beams.i`: generyczny renderer wiązek energetycznych 3D (`a3d_draw_beam_3d`, `64` kroki interpolacji, szybki culling poza ekranem `16..623 × 12..468`).
- **Clipping & Rasteryzer:**
  - `engine/aura3d_clip.i`: przycinanie trójkątów **Sutherland–Hodgman** do `A3D_Z_NEAR = 220` (`a3d_clip_tri_znear`).
  - `engine/aura3d_math.i`: `aura3d_isqrt32`, `aura3d_camera_lookat`, `Z_NEAR = 220` z sentinelem `$7fff7fff` (zero fałszywych `(0,0)`).
  - `engine/aura3d_mesh.i`: ciasny guard-band `[-32..671] × [-32..511]` + limit rozpiętości `260×200 px`.
  - `engine/aura3d_raster.i`: dodano `v2_uv_anim_u/v` w gałęzi przycinania lewej krawędzi `xl < 0`.
- **Sprzętowe Audio Paula (`engine/paula_hal.i`, `engine/paula_mixer.i`):**
  - Dual-Bus (`AUD0/1` muzyka, `AUD2` SFX `28 150 Hz`, `AUD3` głos `16 kHz` do `4.01 s`).
  - Deduplikacja ticku po `vbl_tick` (`p14_last_vbl`), czekanie 2 linii rastra `VHPOSR` przy restarcie DMA, kolejkowanie `p14_zero_b0` po 1 ramce VBL.
  - **2-głosowy mikser addytywny z saturacją `[-127..+127]`** na `AUD2`.
  - **Auto-ducking muzyki** (`18 → 10`) podczas trwania głosu pilota (`p14_vox_active > 0`).
- **Wiki:** zregenerowana pełna dokumentacja (`869` procedur w `docs/wiki/`).

---

## [v2.0.4] — 2026-12-26 (Bare-Metal AGA 640×480, Audio Paula Chip RAM & 32-bit C2P Kalms)
*Zsynchronizowano z Astral Frontier: Solaris v2.0.4:*
- **Bare-Metal AGA `640×480` (`engine/gfx_engine.i`):** własna copperlista `bm_copper` (256 kolorów, 24-bitowa paleta w 8 bankach `BPLCON3`, `0× LoadRGB32`), podwójne buforowanie w `chip_gfx,bss_c`, `LOF` w `vbl_music_server`, `DIWSTOP=$1cc1` (dokładnie `480` linii), sprzętowy `VPOSR` `wait_vbl`.
- **32-bitowy C2P Miki Kalmsa (`engine/c2p_chunky.i`):** 1-przebiegowy `c2p1x1_8_c5` (zero lookupów i mnożeń, `1000/1000` bit-for-bit, `7.0×` szybciej na `Turbo 68040 JIT`).
- **Audio Paula Chip RAM (`engine/paula_hal.i`, `engine/paula_mixer.i`):** `section chip_mod,data_c` (`MEMF_CHIP`), półbufor `32 768` B (`1.16 s`) @ `28 150 Hz` (`signed 8-bit PCM`), 4-liniowe oczekiwanie DMA.
- **Rasteryzator & peryferia (`engine/aura3d_raster.i`, `engine/thea1200_hw.i`):** mikro-optymalizacja pętli `.px_lp` oraz `aga_apply_24bit_fade` przepisane na bare-metal `load_aga_256_palette`.
- **Dokumentacja:** dodano linki do `docs/wiki/Home.md` w `README.md` / `README_EN.md` oraz odświeżono Wiki.

---

## v2.0.3 — Architektura Modułowa 3D (16 Modułów), Oświetlenie Kierunkowe 3D, Pod-obiekty & Bezprzerwaniowe Audio Paula DMA (2026-12-15)

- **Pełna modularyzacja potoku 3D (`engine/aura3d_*.i`):** Rozbito monolit `aura3d_v2.i` na 5 niezależnych modułów rdzenia (`aura3d_math.i`, `aura3d_mesh.i`, `aura3d_raster.i`, `aura3d_envmap.i`, `aura3d_particles.i`) bez żadnych zależności od konkretnych gier.
- **Prawdziwe oświetlenie kierunkowe 3D (`aura3d_calc_cam_sun`):** Stały wektor słońca w przestrzeni świata transformowany co klatkę do przestrzeni kamery dla spójnego cieniowania Lamberta przy dowolnym obrocie kamery `360°`.
- **Hierarchiczne pod-obiekty 3D (`draw_subobject_v2`) i cząsteczki 3D (`aura3d_particles.i`):** Wsparcie dla niezależnie obracających się wieżyczek działowych i pierścieni radarowych, pola 128 gwiazd/pyłu 3D (`aura3d_draw_starfield`) oraz 64 cząsteczek 3D z 16-bitowym testem Z-Buffera.
- **Nowy bezprzerwaniowy podsystem audio Paula (`engine/paula_hal.i` + `engine/paula_mixer.i`):** Wyeliminowano konflikty Level 4 IRQ; kanały `AUD0/1` strumieniują muzykę stereo `28 kHz` z synchronizacją sprzętową `INTREQR` (`8192 B` na półbufor), a `AUD2/3` obsługują efekty SFX i priorytetowy głos pilota z automatycznym wyciszeniem.

## v2.0.0 — Natywny Silnik 3D AGA: 640×480 Non-Interlaced (256 Kolorów), 16-bit Z-Buffer & Unifikacja HAL/IPC (2026-12-10)

- **Natywna rozdzielczość `640×480 Non-Interlaced AGA` (256 kolorów):** Przejście głównego profilu `--profile thea1200` na pełny ekran `640×480` (`307 200 B` Chunky + `614 400 B` 16-bit Z-Buffer, `2 MB ExpMem` w WHDLoad Slave) otwierany systemowo przez `intuition.library` (`OpenScreenTagList` + `AllocScreenBuffer`) bez blokowania AmigaDOS.
- **Pełna unifikacja warstwy HAL & IPC (`v2.0.0`) z `amiga1200-vector-engine`:** Współdzielenie 7 hermetycznych modułów rdzenia (`engine_ipc.i` v2.0, `gfx_engine.i`, `c2p_chunky.i`, `fast_clear.i`, `disk_loader.i`, `vector_engine_unified.i`, `hp_meshes.i`).
- **Nowy 4-aktowy pokaz silnika (`tools/gen_aura_showcase.py` + `demo_v1/main.s`):** Tytanowo-złoty Węzeł Trefoil 3D (672 trójkąty), myśliwiec *Aether Falcon 3D*, Pierścień Reaktora z dwoma orbitującymi rdzeniami energetycznymi w Z-Buforze oraz pole 128 gwiazd 3D z testem głębi Z.
- **Poprawki i optymalizacje MC68040:** Naprawiono nadpisywanie rejestru `d4` (`ul`) w `draw_uv_gouraud_z_tri`, powiększono `v2_g_edge_buf` do `480×40` bajtów (`19 200 B`), zachowano rejestr `d0 = 0` w `clear_chunky` oraz uporządkowano katalog `tools/`.

---

## v1.16.1 — Zabezpieczenie Z-Near (`$ffff`) & Guard-Band Screen Cull (`engine/aura3d_v2.i`) (2026-12-01)

- **Przycinanie Z-Near w przestrzeni kamery (`transform_and_project_verts`):** wierzchołki znajdujące się za lub zbyt blisko płaszczyzny kamery (`Z < 20`) otrzymują znacznik `$ffff` zamiast rzutowania z ujemnym/zerowym `Z`, co całkowicie eliminuje przepełnienia dzielenia i glitche rasteryzera podczas bliskich przelotów obok dużych brył 3D.
- **Guard-Band Screen Cull w `draw_mesh_v2`:** natychmiastowe odrzucanie trójkątów ze znacznikiem `$ffff` oraz poza bezpiecznym zakresem współrzędnych ekranowych (`-480..800`), przy pełnym zachowaniu 16-bitowej skali głębi Z-Buffera (`lsl.w #4`) zgodnej z modułami wody (`ground_grid.i`), cieni (`planar_shadow.i`) i odbić (`mirror_reflect.i`).
- **Paczki wydaniowe THEA1200 / MC68060 / Standard 020:** przebudowane archiwa `.lha`, `_FSUAE.zip`, `.adf` oraz archiwum źródeł `v1.16.1`.

---

## v1.16.0 — Integracja Silnika Wektorowego & Narratora (`EngineIPCBlock` `VECT`) (2026-11-29)

- **Moduł przerywników wektorowych (`engine/vec_cutscene_module.i`, `engine/engine_ipc.i`, `engine/eon_poly_player.i`, `engine/narrator_fx.i`):** bezszwowe wywoływanie intr i odpraw wektorowych z gry 3D przez 64-bajtowy blok `EngineIPCBlock` (`VECT`) ze współdzieleniem `chunky_buf`, płynnym wjazdem Letterboxa, ciągłością `.MOD` i zwrotem decyzji gracza (`` / ``).
- **Generator fabuły z ziarna (`tools/story_seed_gen.py`):** proceduralne generowanie sektorów, frakcji i rozgałęzień dialogowych pod ziarno świata.

---

## [v1.15.1] - 2026-11-28
- **Synchronizacja z *Aether Falcon: Vanguard v0.3.0.0* (`engine/thea1200_hw.i`, `engine/flight_ctrl.i`):**
  - Pełna 8-bitowa rozdzielczość liczników myszy `$DFF00A` bez obcinania małych ruchów oraz akumulator ułamkowy precyzyjnego celowania.
  - Pełny 3-osiowy wektor lotu 3D `(cam_x, cam_y, cam_z)` powiązany z pochyleniem dziobu (`user_pitch`) i kursem (`cam_yaw`).

## [v1.15.0] - 2026-11-27

| <img src="docs/shot_v1150_1.png" width="240"> | <img src="docs/shot_v1150_2.png" width="240"> | <img src="docs/shot_v1150_3.png" width="240"> |
|:---:|:---:|:---:|
| **1. Kinowy Letterbox & 24-Bit AGA Fade** | **2. Moduł Narracyjny & Portret (`cinematic_fx.i`)** | **3. Voxel Space 360°, Woda & Bryły 3D Gouraud** |

- **Teren Voxel Space 3D 360° pod MC68040 (`engine/voxel_space.i`):** przyrostowy raymarching bez mnożenia `muls.w` w wewnętrznej pętli promienia, szybka tablica wierszy `vx_row_lut`, pochylenie horyzontu `cam_pitch`, 320-kolumnowy bufor głębokości `vx_ybuf` oraz falujące odbicia nieba na tafli wody.
- **Obiekty 3D Gouraud, Cienie na Terenie i Cząsteczki (`engine/vec3d_engine.i`, `engine/aura3d_v2.i`):** rzutowanie siatek wielokątnych 3D z testem Z-bufora (`movem.l`), cienie rzucane pod obiektami na zbocza gór (`vec3d_draw_ground_shadow`), słońce 360° z poświatą (*Corona*), warstwa chmur 360°, system 32 cząsteczek 3D oraz rasteryzer linii Bresenhama.
- **Silnik Filmowy i Narracyjny (`engine/cinematic_fx.i`):** płynnie wysuwane i chowane pasy panoramiczne letterbox, okno dialogowe z ramką portretu, efektem maszyny do pisania i animacją ust postaci oraz płynny choreograf kamery.
- **Warstwa Sprzętowa THEA1200 i 32-Bit C2P (`engine/thea1200_hw.i`, `engine/flight_ctrl.i`, `engine/c2p_chunky.i`):** pełny potok 32-bitowy C2P dla profilu `FULL_RES` (`320×256 AGA`), 24-bitowy fader i oświetlenie nastroju na 8 bankach palety AGA (`BPLCON3`), obsługa myszy (`$DFF00A` + LPM) oraz 2-przyciskowego pada (`$DFF016`), a także kontroler lotu 360° z przechyłem skrzydeł i ochroną przed kolizją z terenem.

## [v1.14.5] - 2026-11-25
- **Silnik Terenu Wokselowego 3D i Chmur Wolumetrycznych (`engine/voxel_space.i`):** raycaster *Voxel Space* (Y-buffer horyzontu) przeniesiony z *Aether Falcon: Vanguard* z 3 biomami (archipelag, kanion górski, cytadela wulkaniczna) oraz 16 formacjami chmur 3D.
- **Zunifikowany WHDLoad Slave dla MC68060 (`engine/whdload_slave.s`):** flaga `$0026`, **7.5 MB Fast RAM** (`$00780000`) oraz 32-bitowy rejestr **`CACR = $A0808000`** (*Superscalar*, *Branch Target Cache*, *Instruction/Data Cache*).

## [v1.14.4.2] - 2026-11-24
- **Nowa plansza startowa `320×256` AGA (`F1` w `assets_raw/splash_v114.png` -> `demo_v1/splash_bpl.rle`):** odświeżona grafika tytułowa z Boing Ballem i aktualnym opisem silnika `v1.14.4.2` (`PAL 320x256 + 060 C2P + PHONG`).
- **Naprawa hierarchii Z-Buffera cieni i odbić lustrzanych (`planar_shadow.i`, `mirror_reflect.i`, `ground_grid.i`):** zrównano skalę głębi (`rz << 4`) dla cieni (`+4`), odbić (`+5`) i tafli wody (`+8`) oraz dopasowano perspektywiczny skrót odbić względem `shadow_ground_y`.
- **96-gwiazdowe wielowarstwowe niebo (`draw_256_starfield` w `demo_v1/demo_scenes.i`):** 3× więcej gwiazd na pełnej szerokości ekranu (`320 px`) z 3 prędkościami paralaksy i 3 poziomami jasności.

## [v1.14.4.1] - 2026-11-24
- **Poprawki zgodności dla profilu `standard` / `020` (`320×128`):** wyrównano poziome kadrowanie DMA/Copper (`DIWSTRT=$3891`, `DIWSTOP=$1CD1`, `DDFSTRT=$0038`, `DDFSTOP=$00D0` — pełny napis na dolnym pasku HUD bez przycięcia z lewej) oraz włączono 16× precyzję Z-Buffera tafli wody (`rz << 4`) w trybie `320×128`.
- **Superskalarny konwerter C2P dla `MC68060` (`-DM68060` w `engine/c2p_chunky.i`):** rozpleciony potok `pOEP/sOEP` z parowaniem rejestrów (`a6 = $0f0f0f0f`), eliminacją hazardów RAW i wyrównanymi zapisami 32-bitowymi do Chip RAM w trybie `320×256` dla profilu `060`.
- **Rozbudowany teren 3D (`F7` w `engine/terrain_3d.i`):** zwiększona siatka kanionu `20×16` (`532` trójkąty w trybie `FULL_RES`) oraz dynamiczne odbicia motywu nieba Coppera (`1–4`) w jeziorach z falowaniem lustrzanym.

## [v1.14.4] - 2026-11-24
- **Pełny ekran PAL `320×256` 256 kolorów AGA (`-DFULL_RES`) dla profili `thea1200` i `060`:** 2× wyższa rozdzielczość pionowa C2P (`81 920 B` Chunky + `163 840 B` 16-bit Z-Buffer, pełne kadrowanie `DIWSTRT=$2C91` / `DIWSTOP=$2CD1`, `DDFSTRT=$0038` / `DDFSTOP=$00D0` bez czarnych pasów) dla wszystkich scen 3D, wody, odbić, cieni, terenu, flar, gwiazd i dolnego paska HUD (`Y=246`), przy zachowaniu szybkiego `320×128` dla profilu `standard` (`68EC020` / Android).
- **16× precyzja Z-Buffera tafli wody, mgła horyzontu i symetryczne odbicia (`FULL_RES`):** zrównano skalę głębi wody (`rz << 4`) z rasteryzerem brył 3D (bryły unoszą się wyraźnie nad wodą), dodano zanikanie kafelków we mgle przy horyzoncie (`214/206` → `204/198` → `196/192`), symetryczne odbicia względem `shadow_ground_y` oraz 32-bitowe adresowanie wierszy (`add.l`) w `draw_uv_tri` dla pełnej postaci w scenie finałowej `F8`.
- **Galeria zrzutów ekranu `320×256` (`docs/shot_v1144_*.png`):** dodano rzeczywiste zrzuty ekranu z profilu `THEA1200` w pełnej rozdzielczości PAL `320×256`.

<p>
  <img src="docs/shot_v1144_1.png" width="180" />
  <img src="docs/shot_v1144_2.png" width="180" />
  <img src="docs/shot_v1144_3.png" width="180" />
  <img src="docs/shot_v1144_4.png" width="180" /><br/>
  <img src="docs/shot_v1144_5.png" width="180" />
  <img src="docs/shot_v1144_6.png" width="180" />
  <img src="docs/shot_v1144_7.png" width="180" />
  <img src="docs/shot_v1144_8.png" width="180" />
</p>

## [v1.14.3] - 2026-11-24
- **Trzy obozy wydawnicze (`--profile standard|thea1200|060`):** dedykowane paczki `.lha` i `*_FSUAE.zip` dla bazowej A1200 (`020`), konsoli THEA1200 oraz kart turbo `MC68060`, z hybrydowym startem WHDLoad + `S/startup-sequence`.

## v1.14.3 — Experimental Hi-Res 320x128 (2026-11-24)

<p>
  <img src="docs/shot_v1143_1.png" width="180" />
  <img src="docs/shot_v1143_2.png" width="180" />
  <img src="docs/shot_v1143_3.png" width="180" />
  <img src="docs/shot_v1143_4.png" width="180" /><br/>
  <img src="docs/shot_v1143_5.png" width="180" />
  <img src="docs/shot_v1143_6.png" width="180" />
  <img src="docs/shot_v1143_7.png" width="180" />
  <img src="docs/shot_v1143_8.png" width="180" />
</p>
- **Zwiększenie rozdzielczości renderowania 3D do `320x128` (1x2):** 2x większa ostrość pozioma wszystkich brył 3D, wody, cieni, flar i terenu z natywnym 32-bitowym konwerterem C2P (`32 px/iteracja`) oraz podwojonymi buforami Chunky (`40 KB`) i Z-Buffer (`80 KB`).
- **16-krotnie wyższa precyzja Z-Buffera (`sz << 4`):** wyeliminowano błędy zaokrągleń głębi na krzywiznach Torusa w scenach System Planetarny (`F4`) i Przelot przez Torus (`F5`).
- **Kompensacja proporcji `2:1` dla cząsteczek, Lens Flare i terenu 3D:** zachowano okrągły kształt spalin, proporcje anamorficznych promieni flary oraz odświeżono napisy na planszy tytułowej (`F1`).

## v1.14.2 (2026-11-24)

<p>
  <img src="docs/shot_v114_1.png" width="180" />
  <img src="docs/shot_v114_2.png" width="180" />
  <img src="docs/shot_v114_3.png" width="180" />
  <img src="docs/shot_v114_4.png" width="180" /><br/>
  <img src="docs/shot_v114_5.png" width="180" />
  <img src="docs/shot_v114_6.png" width="180" />
  <img src="docs/shot_v114_7.png" width="180" />
  <img src="docs/shot_v114_8.png" width="180" />
</p>
- **Nowy efekt 3D — Animowane tekstury UV (`v2_uv_anim_u/v`)**: płynące tekstury energetyczne na satelitach w Systemie Planetarnym z zerowym narzutem w pętli pikseli scanline.
- **Nowy efekt 3D — Fresnel Rim-Edge Glow**: poświata krawędziowa na sylwetkach modeli 3D zintegrowana z cieniowaniem Phonga i mapą normalnych.
- **Optymalizacja C2P (`c2p_chunky.i`)**: 32-bitowe maskowanie półbajtów (`and.l #$0f0f0f0f`) we wszystkich 8 grupach konwersji Chunky-to-Planar (wzrost do 22–25 FPS).
- **Naprawa błędów**: eliminacja artefaktów („zębów piły”) przy dolnej krawędzi terenu 3D, poprawa trajektorii przelotu i smugi spalin wahadłowca nad terenem oraz separacja statycznego EnvMap Torusa od animowanych UV satelitów.

## v1.14.1
- **Shader Phonga z Mapą Normalnych (`[P]`):** generator `tools/gen_phong_lut.py` + tablica `engine/phong_norm_lut.bin` (ostre rozbłyski lustrzane i mikro-perturbacja normalnych).
- **Dynamiczne Światło Punktowe na Terenie 3D (`engine/terrain_3d.i`):** ruchome źródło światła krążące nad kanionem i rozświetlające zbocza w czasie rzeczywistym.
- **Animowane Tekstury UV (`engine/aura3d_v2.i`):** płynne przesunięcie fazowe współrzędnych `(U, V)` w rasteryzatorze `draw_uv_z_tri`.
- **Dwujęzyczny HUD i Pasek Opisu Sceny (`[H]` / `[L]` / `[I]`):** stałe etykiety `H HELP` i `L LANG` pod licznikiem FPS, okno pomocy (`H`), przełącznik języka `PL <-> ENG` (`L`) oraz przełącznik widoczności HUD (`I`).
- **Optymalizacja Potoku M68020+:** dwuprzebiegowy 32-bitowy C2P (`c2p_chunky.i`), 14-rejestrowe czyszczenie buforów `movem.l` (`fast_clear.i`), 2048-wpisowa tablica odwrotności `1/x` zamiast `divs.l` (`gen_recip_table.py`), 4 MB `ExpMem` w WHDLoad Slave.

---

## v1.14
- **8-Bitplanowy Ekran Startowy AGA (`320x256`, 256 kolorów):** strumieniowa dekompresja RLE planszy tytułowej (`F1`).
- **Falująca Tafla Wody i Lustrzane Odbicia (`M`):** perspektywiczna woda z modulacją sinusoidalną oraz odbicia obiektów sortowane w 16-bitowym Z-Bufferze.
- **Rozbłyski Soczewkowe 3D / Lens Flare (`L`):** promienie anamorficzne i 3 krążki dyfrakcyjne z testem zasłonięcia w Z-Bufferze + błyski lustrzane (Specular Highlights).
- **Przelot nad Terenem 3D (`engine/terrain_3d.i`):** proceduralny teren `64x64` z mapy wysokości z cieniowaniem stoków, jeziorami i szczytami (`F7`).
- **Wielomateriałowy Wahadłowiec (`576` tris, `F3`) i Model `.OBJ` Suzanne (`968` tris, `F6`).**
- **Przełącznik Scen (`F1`–`F8`, `Tab`) oraz ekranowy panel pomocy.**

---

## v1.13
- Pełnoekranowa perspektywiczna podłoga szachownicowa 3D z Z-Bufferem i optymalizacją pętli `dbf` na M68020.
- Wielomateriałowy wahadłowiec (`576` trójkątów) oraz potok siatek `1008` trójkątów (Torus / Vertex Morphing).
- Konwerter `tools/png_to_aga.py` dla tekstur UV `64x64` oraz pełnoekranowych obrazów 8-bitplanowych AGA.
- Licznik FPS HUD, cienie rzucane 3D (Planar Shadows), satynowy chrom i mgła głębi Z-Fog.

---

## v1.3

<p>
  <img src="docs/shot_v13_1.png" width="180" />
  <img src="docs/shot_v13_2.png" width="180" />
  <img src="docs/shot_v13_3.png" width="180" />
  <img src="docs/shot_v13_4.png" width="180" />
</p>
- **Perspektywiczna Podłoga 3D (`engine/ground_grid.i`):** raycasting płaszczyzny na `Y=62` z pełnym sortowaniem głębi w 16-bitowym Z-Bufferze, cieniowaniem horyzontu i przełącznikiem `G`.
- **Siatki High-Poly i Potok 2048 Wierzchołków (`engine/aura3d_v2.i`, `tools/mesh_conv.py`):** powiększenie buforów wierzchołków do 2048 oraz generowanie siatek Torus/Morph (`1008` tris) i wahadłowca (`576` tris).
- **Konwerter PNG do Amiga AGA (`tools/png_to_aga.py`):** konwersja plików `.png` na tekstury UV `64x64`, 24-bitowe palety 256 kolorów + 16-poziomową tablicę `shade_lut_v2.bin` oraz surowe bitplany `320x256`.

---

## v1.2
- **Natywny Licznik FPS HUD (`engine/hud_fps.i`):** ostry licznik `FPS:XX` na 8 bitplanach `320x256` w prawym górnym rogu.
- **Cienie Rzucane 3D (`engine/planar_shadow.i`):** rzutowanie geometrii w czasie rzeczywistym na płaszczyznę podłoża z testem 16-bitowego Z-Buffera (`C`).
- **Satynowa Mapa Środowiskowa (`demo_v1/chrome_tex.bin`):** płynne metaliczne odbicia stali, srebrnego horyzontu i piaskowca na bryłach 3D.

---

## v1.1
- **System Cząsteczek 3D (`engine/particle_trail.i`):** emiter spalin z podwójnych dysz wahadłowca w przestrzeni świata z sortowaniem głębi w 16-bitowym Z-Bufferze.
- **24-Bitowy Gradient Nieba Coppera AGA (`engine/copper_sky.i`):** sprzętowa modulacja `COLOR00` dla 228 linii okna PAL przy **0 cykli CPU** (4 motywy atmosferyczne `1`–`4`).
- **Mgła Głębi Z-Fog (`engine/aura3d_v2.i`):** tłumienie jasności wierzchołków zależne od odległości `sz` (`F`).
- **Sterowanie w Czasie Rzeczywistym (`engine/input_ctrl.i`):** obsługa joysticka w Porcie 2 (`JOY1DAT` + Fire) oraz klawiatury CIA-A (`$BFEC01`).

---

## v1.0 — Baseline Release

<p>
  <img src="docs/demo_v1_preview.jpg" width="360" />
</p>
- **Architektura M68020+ / AGA:** potok zablokowany na `50.00 Hz PAL` (`wait_vbl`), podwójne buforowanie ekranów, wypełnianie wielokątów z tablicą prefiksów XOR (`fill_lut`) oraz sprzętowy antyaliasing Blitterem (`BLTCON0=$1dfc`).
- **Dźwięk Paula 4CH DMA i WHDLoad Slave v17:** odtwarzanie audio bez zależności od plików Kickstart ROM (`ws_KickSize=0`).
