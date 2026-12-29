**Nawigacja:** [Strona Główna](Home.md) | [Architektura](Architecture.md) | [Mapa Pamięci](Memory-Map.md) | [AGA & Paula](Hardware-AGA-Paula.md) | [Moduły](Modules.md) | [Stałe & Rejestry](Constants.md) | [Struktura](Structure.md) | [Indeks API](API-Reference.md)

---

# Stałe i Rejestry (`equ`: 104)

| Plik | Linia | Stała | Wartość |
|---|---:|---|---|
| `demo_battle/main.s` | 16 | `DEMO_STAR_COUNT` | `128` |
| `demo_battle/main.s` | 17 | `BATTLE_CENTER_Z` | `4000` |
| `engine/aura3d_clip.i` | 156 | `A3D_Z_NEAR` | `220` |
| `engine/aura3d_particles.i` | 6 | `A3D_MAX_PART` | `64` |
| `engine/aura3d_particles.i` | 7 | `A3D_PART_SIZE` | `24              ; x.l(0), y.l(4), z.l(8), vx.w(12), vy.w(14), vz.w(16), life.w(18), col.b(20), pad.b(21)` |
| `engine/aura3d_scene.i` | 32 | `A3D_MAX_ENTS` | `16` |
| `engine/aura3d_scene.i` | 33 | `A3D_ENT_SIZE` | `64` |
| `engine/aura3d_scene.i` | 35 | `A3D_E_POS_X` | `0` |
| `engine/aura3d_scene.i` | 36 | `A3D_E_POS_Y` | `4` |
| `engine/aura3d_scene.i` | 37 | `A3D_E_POS_Z` | `8` |
| `engine/aura3d_scene.i` | 38 | `A3D_E_VEL_X` | `12` |
| `engine/aura3d_scene.i` | 39 | `A3D_E_VEL_Y` | `16` |
| `engine/aura3d_scene.i` | 40 | `A3D_E_VEL_Z` | `20` |
| `engine/aura3d_scene.i` | 41 | `A3D_E_YAW` | `24` |
| `engine/aura3d_scene.i` | 42 | `A3D_E_PITCH` | `26` |
| `engine/aura3d_scene.i` | 43 | `A3D_E_ROLL` | `28` |
| `engine/aura3d_scene.i` | 44 | `A3D_E_FWD_X` | `30` |
| `engine/aura3d_scene.i` | 45 | `A3D_E_FWD_Y` | `32` |
| `engine/aura3d_scene.i` | 46 | `A3D_E_FWD_Z` | `34` |
| `engine/aura3d_scene.i` | 47 | `A3D_E_HULL` | `36` |
| `engine/aura3d_scene.i` | 48 | `A3D_E_RADIUS` | `38` |
| `engine/aura3d_scene.i` | 49 | `A3D_E_MASS` | `40` |
| `engine/aura3d_scene.i` | 50 | `A3D_E_TYPE` | `42` |
| `engine/aura3d_scene.i` | 51 | `A3D_E_TEAM` | `43` |
| `engine/aura3d_scene.i` | 52 | `A3D_E_FLAGS` | `44` |
| `engine/aura3d_scene.i` | 53 | `A3D_E_AI_MODE` | `45` |
| `engine/aura3d_scene.i` | 54 | `A3D_E_AI_TIMER` | `46` |
| `engine/aura3d_scene.i` | 55 | `A3D_E_MAX_SPD` | `48` |
| `engine/aura3d_scene.i` | 56 | `A3D_E_TURN_RATE` | `50` |
| `engine/aura3d_scene.i` | 57 | `A3D_E_TGT_IDX` | `52` |
| `engine/aura3d_scene.i` | 58 | `A3D_E_SHIELD` | `54` |
| `engine/aura3d_scene.i` | 59 | `A3D_E_PHASE` | `56` |
| `engine/aura3d_scene.i` | 60 | `A3D_E_FIRE_CD` | `57` |
| `engine/aura3d_scene.i` | 62 | `A3D_ENT_F_ALIVE` | `1` |
| `engine/aura3d_scene.i` | 63 | `A3D_ENT_F_CAPITAL` | `2` |
| `engine/aura3d_scene.i` | 64 | `A3D_ENT_F_PLAYER` | `4` |
| `engine/copper_sky.i` | 1 | `BPLCON3` | `$106` |
| `engine/copper_sky.i` | 2 | `COLOR00` | `$180` |
| `engine/copper_sky.i` | 12 | `SKY_LINES` | `256                 ; pelne 256 linii PAL od $2c (44) do $12b (299)` |
| `engine/copper_sky.i` | 13 | `SKY_VSTART` | `$2c` |
| `engine/copper_sky.i` | 15 | `SKY_LINES` | `228                 ; od $38 (56) do $11b (283)` |
| `engine/copper_sky.i` | 16 | `SKY_VSTART` | `$38` |
| `engine/engine_ipc.i` | 7 | `IPC_MAGIC_ID` | `$56454354   ; "VECT" - sygnatura kontrolna protokolu` |
| `engine/engine_ipc.i` | 8 | `IPC_ABI_VER` | `$0002       ; Wersja 2.0 (640x480 + wyrownanie 4B)` |
| `engine/engine_ipc.i` | 10 | `IPC_MODE_HI` | `0           ; Planarny + 64-bitowy Blitter AA / Hi-Res` |
| `engine/engine_ipc.i` | 11 | `IPC_MODE_COLOR` | `1           ; Wielokolorowy Eon C2P + Dynamiczny Copper` |
| `engine/engine_ipc.i` | 12 | `IPC_MODE_640X480` | `2           ; Zunifikowany tryb 640x480 PAL HIRES LACE 256c` |
| `engine/engine_ipc.i` | 14 | `IPC_F_STANDALONE` | `0           ; Pelne przejecie sprzetu przez silnik` |
| `engine/engine_ipc.i` | 15 | `IPC_F_EMBEDDED` | `1           ; Wspoldzieli bufory Chip/Fast RAM i VBL` |
| `engine/engine_ipc.i` | 16 | `IPC_F_KEEP_AUDIO` | `2           ; Nie resetuje DMA audio / kontynuuje .MOD` |
| `engine/engine_ipc.i` | 17 | `IPC_F_ALLOW_SKIP` | `4           ; Zezwala na przerwanie przez Fire / LMB / ESC` |
| `engine/engine_ipc.i` | 19 | `IPC_ST_OK` | `0           ; Odtworzono do konca` |
| `engine/engine_ipc.i` | 20 | `IPC_ST_SKIPPED` | `1           ; Przerwane przez uzytkownika` |
| `engine/engine_ipc.i` | 21 | `IPC_ST_CHOICE` | `2           ; Uzytkownik wybral opcje (IPC_CHOICE_OUT = 1 lub 2)` |
| `engine/engine_ipc.i` | 22 | `IPC_ST_ERR_MAGIC` | `-1          ; Nieprawidlowy naglowek "VECT"` |
| `engine/engine_ipc.i` | 23 | `IPC_ST_ERR_VER` | `-2          ; Niezgodna wersja ABI` |
| `engine/engine_ipc.i` | 26 | `IPC_MAGIC` | `0           ; .l musi wynosic "VECT" ($56454354)` |
| `engine/engine_ipc.i` | 27 | `IPC_VERSION` | `4           ; .w musi wynosic IPC_ABI_VER ($0002)` |
| `engine/engine_ipc.i` | 28 | `IPC_MODE` | `6           ; .w IPC_MODE_HI / COLOR / 640X480` |
| `engine/engine_ipc.i` | 29 | `IPC_FLAGS` | `8           ; .w maska bitowa IPC_F_*` |
| `engine/engine_ipc.i` | 30 | `IPC_FRAME_CNT` | `10          ; .w liczba klatek do odtworzenia` |
| `engine/engine_ipc.i` | 31 | `IPC_AUDIO_TYPE` | `12          ; .w 0=brak, 1=ProTracker .MOD, 2=Strumien PCM` |
| `engine/engine_ipc.i` | 32 | `IPC_ACTIVE_BUF` | `14          ; .w indeks aktywnego bufora ekranu (0 lub 1)` |
| `engine/engine_ipc.i` | 35 | `IPC_SCENE_PTR` | `16          ; .l wskaznik na tablice klatek (0 = wbudowana)` |
| `engine/engine_ipc.i` | 36 | `IPC_PAL_PTR` | `20          ; .l wskaznik na palete 24-bit AGA (0 = domyslna)` |
| `engine/engine_ipc.i` | 37 | `IPC_AUDIO_PTR` | `24          ; .l wskaznik na dane .MOD lub bufor PCM (0 = brak)` |
| `engine/engine_ipc.i` | 38 | `IPC_SCRIPT_PTR` | `28          ; .l wskaznik na tablice napisow/cue_table` |
| `engine/engine_ipc.i` | 39 | `IPC_TEXTS_PTR` | `32          ; .l wskaznik na tablice tekstow` |
| `engine/engine_ipc.i` | 40 | `IPC_CHUNKY_PTR` | `36          ; .l wspoldzielony bufor chunky 640x480 (307200 B)` |
| `engine/engine_ipc.i` | 41 | `IPC_BPL0_PTR` | `40          ; .l wspoldzielony ekran Chip RAM #0 (307200 B)` |
| `engine/engine_ipc.i` | 42 | `IPC_BPL1_PTR` | `44          ; .l wspoldzielony ekran Chip RAM #1 (307200 B)` |
| `engine/engine_ipc.i` | 43 | `IPC_SEED_IN` | `48          ; .l 32-bitowe ziarno / kontekst swiata od gry` |
| `engine/engine_ipc.i` | 46 | `IPC_STATUS_OUT` | `52          ; .w kod zakonczenia (IPC_ST_*)` |
| `engine/engine_ipc.i` | 47 | `IPC_CHOICE_OUT` | `54          ; .w decyzja gracza (0=brak, 1=Opcja 1, 2=Opcja 2)` |
| `engine/engine_ipc.i` | 48 | `IPC_LAST_FRAME` | `56          ; .w numer ostatniej wyswietlonej klatki` |
| `engine/engine_ipc.i` | 49 | `IPC_MOD_POS_OUT` | `58          ; .w pozycja utworu .MOD przy wyjsciu` |
| `engine/engine_ipc.i` | 50 | `IPC_PARAM_OUT` | `60          ; .l wynik / zaktualizowany stan zwracany do gry` |
| `engine/engine_ipc.i` | 51 | `IPC_BLOCK_SIZE` | `64          ; Dokladnie 4 linie cache MC68040 (4 * 16B)` |
| `engine/gfx_engine.i` | 9 | `CUSTOM` | `$dff000` |
| `engine/gfx_engine.i` | 10 | `INTENA` | `$09a` |
| `engine/gfx_engine.i` | 11 | `INTREQR` | `$01e` |
| `engine/gfx_engine.i` | 12 | `INTREQ` | `$09c` |
| `engine/gfx_engine.i` | 13 | `DMACON` | `$096` |
| `engine/gfx_engine.i` | 14 | `CIAAPRA` | `$bfe001` |
| `engine/gfx_engine.i` | 16 | `BM_PLANE_SZ` | `80*480              ; 38400 bajtow na 1 bitplan (640x480)` |
| `engine/gfx_engine.i` | 17 | `BM_BUF_SZ` | `BM_PLANE_SZ*8       ; 307200 bajtow na 8 bitplanow` |
| `engine/particle_trail.i` | 7 | `PTRAIL_MAX` | `64                  ; potega 2 (64 czasteczki * 16B = 1024B)` |
| `engine/particle_trail.i` | 8 | `PTRAIL_MASK` | `(PTRAIL_MAX-1)` |
| `engine/particle_trail.i` | 9 | `PTRAIL_LIFE` | `32                  ; czas zycia pojedynczej czasteczki` |
| `engine/paula_hal.i` | 9 | `P14_SFX_SMP` | `22050           ; 22050 probek @ 28150 Hz = 0.78 s (AUD2)` |
| `engine/paula_hal.i` | 10 | `P14_VOX_SMP` | `65536           ; 65536 probek @ 28150 Hz = 2.33 s (AUD3, pelne komunikaty!)` |
| `engine/paula_hal.i` | 11 | `P14_BUF_SMP` | `P14_SFX_SMP     ; zgodnosc wsteczna` |
| `engine/paula_hal.i` | 12 | `P14_MUS_BLK` | `4096            ; 4096 probek @ 28150 Hz = 145 ms (mikser 14-bit)` |
| `engine/terrain_3d.i` | 6 | `TER_COLS` | `20` |
| `engine/terrain_3d.i` | 7 | `TER_ROWS` | `16` |
| `engine/terrain_3d.i` | 9 | `TER_COLS` | `16` |
| `engine/terrain_3d.i` | 10 | `TER_ROWS` | `13` |
| `engine/thea1200_hw.i` | 200 | `CD32B_RED` | `0` |
| `engine/thea1200_hw.i` | 201 | `CD32B_BLUE` | `1` |
| `engine/thea1200_hw.i` | 202 | `CD32B_GREEN` | `2` |
| `engine/thea1200_hw.i` | 203 | `CD32B_YELLOW` | `3` |
| `engine/thea1200_hw.i` | 204 | `CD32B_FORWARD` | `4` |
| `engine/thea1200_hw.i` | 205 | `CD32B_REVERSE` | `5` |
| `engine/thea1200_hw.i` | 206 | `CD32B_PLAY` | `6` |
