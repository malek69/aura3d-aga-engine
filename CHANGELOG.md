# Changelog — AURA-3D AGA Engine

## — 2026-12-10
### Added
* Przejście na natywną rozdzielczość **640×480 Non-Interlaced AGA** z alokacją `2 MB ExpMem` w WHDLoad Slave.
* Nowy 4-aktowy pokaz silnika (`tools/gen_aura_showcase.py` + `demo_v1/main.s`) z dedykowaną paletą 256 kolorów (tytan, złoto, cyjan plazmowy, karmazyn), bankiem tekstur 64×64 i 128 gwiazdami 3D testowanymi przeciwko Z-Buforowi.
* Pełna unifikacja warstwy sprzętowej (`gfx_engine.i`, `c2p_chunky.i`, `fast_clear.i`, `engine_ipc.i` v2.0) z `amiga1200-vector-engine`.

### Fixed
* Naprawiono nadpisywanie rejestru `d4` (`ul`) w `draw_uv_gouraud_z_tri` oraz powiększono `v2_g_edge_buf` do `480×40` bajtów (`19 200 B`).
* Naprawiono zachowanie zera w rejestrze `d0` wewnątrz pętli `clear_chunky` (`fast_clear.i`) oraz wyrównano układ tablic `disp_bpl1..8` / `draw_bpl1..8`.
* Oczyszczono katalog `tools/` z przestarzałych skryptów eksperymentalnych.
