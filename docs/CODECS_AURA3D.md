# Kodeki i lekkie dekodery M68k — Aura3D AGA Engine

Zasada: **ciężkie kodowanie wykonujemy na PC (Python), a na Amidze 1200 / THEA1200 pracują wyłącznie lekkie, JIT-clean dekodery M68k**.

## Zaimplementowane moduły (`engine/`)

| Moduł | Funkcje | Przeznaczenie |
|---|---|---|
| `engine/aura3d_lz4.i` | `a3d_lz4_decode`, `a3d_lz4_decode_xor`, `a3d_lz4_xor_apply` | Dekompresja bloków **LZ4** i `XOR delta` (siatki `MSH1`, gadające głowy `HDC1`, cutscenki `CDL1`). Zero zmiennych zapisywalnych w `section code`. |
| `engine/aura3d_adpcm.i` | `a3d_adpcm_decode` | Dekoder **IMA ADPCM 4:1** (`8 KB/s` → `16-bit signed PCM BE @ 32 KB/s`) dla 14-bitowego miksera Pauli (`engine/paula_mixer.i`). |
| `engine/aura3d_worm.i` | `a3d_worm_run`, `a3d_worm_list_run` | Proceduralne „robaczki” **`UMF_WORM`** (`opcode 6`, pakiety `14 B`), przycinane do aktywnego okna `a3d_clip_ymin..a3d_clip_ymax`. |
| `engine/paula_mixer.i` | `paula14_mix_frame`, `p14_trigger_sfx`, `p14_trigger_sfx_dist` | Programowy mikser **14-bit Pauli @ `28 150 Hz`** (muzyka + auto-ducking + 2× SFX 16-bit + resampler głosu 16 kHz + opcjonalne tłumienie dystansu 3D `-6 / -12 / -18 dB`). |
| `engine/solaris_stream.i` | `solaris_adp1_find_clip`, `solaris_adp1_play_clip`, `solaris_hdc1_decode_frame` | Lekki streamer paczek `ADP1` (audio 4:1) i `HDC1` (głowy `XOR delta + LZ4`) prosto do 14-bitowej Pauli i `chunky_buf`. |
| `engine/aura3d_mesh.i` | `aura3d_draw_starfield`, `draw_mesh_v2` | Gwiazdy 3D z pełnym **32-bitowym `mulu.w #640,d0`** (zero 16-bitowego overflowu dla `Y = 56..415`). |

## Formaty pakietów danych (`HDC1`, `ADP1`, `CDL1`, `MSH1`)

| Format | Narzędzie (PC) | Opis | Wynik kompresji |
|---|---|---|---|
| **`HDC1`** (`data/faces_delta.lz4`) | `tools/pack_heads_delta_lz4.py` | Pełne animacje gadających głów `48×48` (`18` postaci × `15` kl. = `270` kl., `XOR delta + LZ4`). | `622 080 B → 294 999 B` (**`47.4%`**, roundtrip OK) |
| **`ADP1`** (`data/solaris_sfx.adp` / `solaris_voice.adp`) | `tools/pack_solaris_audio.py` | **`56` oryginalnych klipów audio Solarisa** (`IMA ADPCM 4:1`, `11 025 Hz` mono). | `4,97 MB → 1,22 MB` (**`25.0%`**, `4:1`) |
| **`CDL1`** (`data/intro_cut.cdl`) | `tools/pack_cutscene_delta_lz4.py` | Wstawki / cutscenki `160×90 @ 10 FPS` (`XOR delta + LZ4`), streamowane z dysku HDF. | `432 000 B → 200 353 B` (**`46.4%`**, roundtrip OK) |
| **`MSH1`** (`data/models/*.msh`) | `tools/export_solaris_msh_pack.py` | `10` oryginalnych modeli 3D Solarisa z `packs/` (`bad_idx = 0`). | `123 130 B` łącznie |

## Audyt nazw i literatura
- **Audyt etykiet M68k (2026-12-30):** `195` unikalnych etykiet globalnych w `aura3d_*.i` / `solaris_*.i` / `paula_*.i`, **`0` duplikatów**.
- **Źródła:** *Amiga Hardware Reference Manual (3rd Ed.)*, *AmigaOS 3.1 RKM: Libraries*, Linux `drivers/video/fbdev/amifb.c`, specyfikacje **LZ4**, **IMA ADPCM**, *FreeSpace 2 Open / Solaris*.

## Tryb graficzny `640×480` AGA `MULTISCAN:Productivity` NON-INTERLACED
W katalogu `data/monitors/` znajdują się oryginalne sterowniki monitora (`Multiscan`, `Multiscan.info`, `VGAOnly`), które pozwalają uruchomić prawdziwy ekran **`640×480` AGA, 256 kolorów, NON-INTERLACED (zero `LACE`)** przez `OpenScreenTagList($00039024)` + `LoadRGB32`.
