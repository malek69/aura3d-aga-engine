**Nawigacja:** [Strona Główna](Home.md) | [Architektura](Architecture.md) | [Mapa Pamięci](Memory-Map.md) | [AGA & Paula](Hardware-AGA-Paula.md) | [Moduły](Modules.md) | [Stałe & Rejestry](Constants.md) | [Struktura](Structure.md) | [Indeks API](API-Reference.md)

---

# Układy AGA i Bezprzerwaniowe Audio Paula DMA (`v2.0.6`)

## Grafika Bare-Metal AGA (`640×480 PAL HIRES LACE`, `256` kolorów, `BEAMCON0 = $0020`)
- **8 bitplanów (`BPLCON0 = $8211`, `BEAMCON0 = $0b88`, `FMODE = $0003`):** natywny tryb `640×480` sterowany własną copperlistą **`bm_copper`** w Chip RAM (`chip_gfx,bss_c`) — bez konieczności `Intuition OpenScreenTagList` czy `WaitTOF()`.
- **Paleta 24-bitowa (`BPLCON3`):** 256 kolorów wpisywanych do 8 banków × 32 rejestry (`LOCT=0` górne nibble, `LOCT=1` dolne nibble) przez `load_aga_256_palette`.
- **Podwójne buforowanie Chip RAM:** `bm_bpl0` (`307 200 B`) i `bm_bpl1` (`307 200 B`) przełączane sprzętowo na polu VBL.
- **Konwersja C2P (`engine/c2p_chunky.i`):** 1-przebiegowy 32-bitowy algorytm Miki Kalmsa (`c2p1x1_8_c5`, `9600 × 32 px = 307 200 px`). *Uwaga optymalizacyjna:* w kolejnym etapie planowane jest przeniesienie `c2p_cnt` i `c2p_p5..p8` z pamięci do rejestrów dla przyspieszenia na fizycznym THEA1200.

## Bezprzerwaniowe Audio Paula DMA (`engine/paula_hal.i`, `engine/paula_mixer.i`)
- **Zero konfliktów Level 4 IRQ** podczas operacji AmigaDOS i przełączania buforów AGA.
- **Sprzętowe parowanie `14-bit` Paula (`28 150 Hz`, styl UNZ / *R4aCPC*):** **`AUD0` (`vol=64`, hi) + `AUD3` (`vol=1`, lo) = L**, **`AUD1` (`vol=64`, hi) + `AUD2` (`vol=1`, lo) = P** (`DMACON = $820f`, podwójny bufor `p14_mus_b0/b1` + `p14_lo_b0/b1` po `4 096 B` ≈ `145 ms`, `chip_mod = 16 514 B`).
- **Programowy mikser CPU (`engine/paula_mixer.i`):** sumuje w `32-bit` z saturacją `[-32768..+32767]` muzykę (pętla + auto-ducking `-6 dB`), **2 niezależne głosy SFX `16-bit BE`** prosto z Fast/ROM RAM oraz **głos/radio `16 kHz → 28 150 Hz`** (resampling `16.16`, `step = 37249`).
- **Deduplikacja ticku:** po `hw_vbl_cnt` (`p14_last_vbl`) — zero podwójnego odliczania timerów w jednej ramce VBL.
- *(Uwaga: starsze demo pokazowe `v2.0.3` używa 4-kanałowego odtwarzacza ProTracker `.MOD` — `engine/pt_player.i`.)*
