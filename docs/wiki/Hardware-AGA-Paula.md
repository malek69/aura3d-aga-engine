**Nawigacja:** [Strona Główna](Home.md) | [Architektura](Architecture.md) | [Mapa Pamięci](Memory-Map.md) | [AGA & Paula](Hardware-AGA-Paula.md) | [Moduły](Modules.md) | [Stałe & Rejestry](Constants.md) | [Struktura](Structure.md) | [Indeks API](API-Reference.md)

---

# Układy AGA i Bezprzerwaniowe Audio Paula DMA (`v2.0.5`)

## Grafika Bare-Metal AGA (`640×480` Non-Interlaced, 256 kolorów)
- **8 bitplanów (`BPLCON0 = $8211`, `BEAMCON0 = $0b88`, `FMODE = $0003`):** natywny tryb `640×480` sterowany własną copperlistą **`bm_copper`** w Chip RAM (`chip_gfx,bss_c`) — bez konieczności `Intuition OpenScreenTagList` czy `WaitTOF()`.
- **Paleta 24-bitowa (`BPLCON3`):** 256 kolorów wpisywanych do 8 banków × 32 rejestry (`LOCT=0` górne nibble, `LOCT=1` dolne nibble) przez `load_aga_256_palette`.
- **Podwójne buforowanie Chip RAM:** `bm_bpl0` (`307 200 B`) i `bm_bpl1` (`307 200 B`) przełączane sprzętowo na polu VBL.
- **Konwersja C2P (`engine/c2p_chunky.i`):** 1-przebiegowy 32-bitowy algorytm Miki Kalmsa (`c2p1x1_8_c5`, `9600 × 32 px = 307 200 px`). *Uwaga optymalizacyjna:* w kolejnym etapie planowane jest przeniesienie `c2p_cnt` i `c2p_p5..p8` z pamięci do rejestrów dla przyspieszenia na fizycznym THEA1200.

## Bezprzerwaniowe Audio Paula DMA (`engine/paula_hal.i`, `engine/paula_mixer.i`)
- **Zero konfliktów Level 4 IRQ** podczas operacji AmigaDOS i przełączania buforów AGA.
- **`AUD0` / `AUD1` (Muzyka stereo `28 150 Hz`):** `signed 8-bit PCM`, podwójny bufor `p14_mus_b0` / `p14_mus_b1` w `section chip_mod,data_c` (`MEMF_CHIP`, do `32 768 B` na półbufor), synchronizacja sprzętowym bitem `INTREQR` (`$dff01e`).
- **`AUD2` (SFX `28 150 Hz`):** **2-głosowy mikser addytywny** z saturacją `[-127..+127]`, obsługą priorytetów (`p14_sfx_prio`) i kolejkowaniem ciszy `p14_zero_b0` po 1 ramce VBL.
- **`AUD3` (Głos `16 kHz` `s16be`):** priorytetowy kanał mowy (do `4.01 s`, `period=222`) z **auto-duckingiem muzyki** (`18 → 10`) podczas `p14_vox_active > 0`.
- **Zabezpieczenia sprzętowe:** deduplikacja ticku po `vbl_tick` (`p14_last_vbl`) oraz 2-liniowy odstęp rastra `VHPOSR` (`$dff006`) między stop i start DMA `AUD2`/`AUD3`.
- *(Uwaga: starsze demo pokazowe `v2.0.3` używa 4-kanałowego odtwarzacza ProTracker `.MOD` — `engine/pt_player.i`.)*
