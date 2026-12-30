# Kodeki i lekkie dekodery M68k — Aura3D AGA Engine

Zasada: **ciężkie kodowanie wykonujemy na PC (Python), a na Amidze 1200 / THEA1200 pracują wyłącznie lekkie, JIT-clean dekodery M68k**.

## Zaimplementowane moduły (`engine/`)

| Moduł | Funkcje | Przeznaczenie |
|---|---|---|
| `engine/aura3d_lz4.i` | `a3d_lz4_decode`, `a3d_lz4_decode_xor`, `a3d_lz4_xor_apply` | Dekompresja bloków **LZ4** i `XOR delta` (siatki `MSH1`, gadające głowy `HDC1`, cutscenki `CDL1`). Zero zmiennych zapisywalnych w `section code`. |
| `engine/aura3d_adpcm.i` | `a3d_adpcm_decode` | Dekoder **IMA ADPCM 4:1** (`8 KB/s` → `16-bit signed PCM BE @ 32 KB/s`) dla 14-bitowego miksera Pauli (`engine/paula_mixer.i`). |
| `engine/aura3d_worm.i` | `a3d_worm_run`, `a3d_worm_list_run` | Proceduralne „robaczki” **`UMF_WORM`** (`opcode 6`, pakiety `14 B`), przycinane do aktywnego okna `a3d_clip_ymin..a3d_clip_ymax`. |
| `engine/paula_mixer.i` | `paula14_mix_frame`, `p14_trigger_sfx`, `p14_trigger_sfx_dist` | Programowy mikser **14-bit Pauli @ `28 150 Hz`** (muzyka + auto-ducking + 2× SFX 16-bit + resampler głosu 16 kHz + opcjonalne tłumienie dystansu 3D `-6 / -12 / -18 dB`). |
| `engine/aura3d_mesh.i` | `aura3d_draw_starfield`, `draw_mesh_v2` | Gwiazdy 3D z pełnym **32-bitowym `mulu.w #640,d0`** (zero 16-bitowego overflowu dla `Y = 56..415`). |

## Formaty pakietów danych (`HDC1`, `ADP1`, `CDL1`)

| Format | Narzędzie (PC) | Opis | Wynik kompresji |
|---|---|---|---|
| **`HDC1`** (`data/faces_delta.lz4`) | `tools/pack_heads_delta_lz4.py` | Pełne animacje gadających głów `48×48` (`XOR delta + LZ4`, `45` klatek dla `3` postaci). | `103 680 B → 44 287 B` (**`42.7%`**, roundtrip OK) |
| **`ADP1`** (`data/sfx_pack.adp`) | `tools/pack_audio_adpcm.py` | Klipy głosowe `16-bit PCM BE` skompresowane **IMA ADPCM 4:1**. | `96 000 B → 24 079 B` (**`25.1%`**, kompresja `4:1`) |
| **`CDL1`** (`data/intro_cut.cdl`) | `tools/pack_cutscene_delta_lz4.py` | Wstawki / cutscenki `160×90 @ 10 FPS` (`XOR delta + LZ4`), streamowane z dysku HDF. | `432 000 B → 200 353 B` (**`46.4%`**, roundtrip OK) |

## Tryb graficzny `640×480` AGA `MULTISCAN:Productivity` NON-INTERLACED
W katalogu `data/monitors/` znajdują się oryginalne sterowniki monitora (`Multiscan`, `Multiscan.info`, `VGAOnly`), które pozwalają uruchomić prawdziwy ekran **`640×480` AGA, 256 kolorów, NON-INTERLACED (zero `LACE`)** przez `OpenScreenTagList($00039024)` + `LoadRGB32`.
