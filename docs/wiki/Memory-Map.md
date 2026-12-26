**Nawigacja:** [Strona Główna](Home.md) | [Architektura](Architecture.md) | [Mapa Pamięci](Memory-Map.md) | [AGA & Paula](Hardware-AGA-Paula.md) | [Moduły](Modules.md) | [Stałe & Rejestry](Constants.md) | [Struktura](Structure.md) | [Indeks API](API-Reference.md)

---

# Mapa Pamięci Aura3D AGA (`640×480`, 256 kolorów)

Typowe wymagania dla pełnego potoku `640×480`: **2 MB Chip RAM + 8 MB Fast RAM** (`MC68040/060` lub **THEA1200**).

## Kluczowe bufory silnika
| Bufor / Sekcja | Pamięć | Rozmiar | Przeznaczenie |
| :--- | :--- | :---: | :--- |
| **`chunky_buf`** | Fast RAM (`fastram_bss`) | `307 200 B` | Liniowy bufor 8-bitowy `640×480` przed konwersją C2P (`c2p_chunky.i`). |
| **`zbuf_3d`** | Fast RAM (`fastram_zbuf`) | `614 400 B` | 16-bitowy Z-Buffer (`640×480×2`), czyszczony przez `clear_zbuffer_v2` (`$7fff7fff`). |
| **`a3d_ents`** | Fast RAM (`bss`) | `1 024 B` | Rejestr sceny 3D (`16` encji × `64 B`) w `engine/aura3d_scene.i`. |
| **`v2_g_edge_buf`** | Fast RAM (`bss`) | `19 200 B` | Tablica krawędzi skanlinii (`480 × 40 B`). |
| **`bm_copper`** | **Chip RAM** (`chip_gfx`) | `4 096 B` | Własna copperlista AGA (`640×480`, 8 banków `BPLCON3`). |
| **`bm_bpl0` / `bm_bpl1`** | **Chip RAM** (`chip_gfx`) | `614 400 B` | Podwójny bufor 8 bitplanów AGA (`2 × 307 200 B`). |
| **`p14_mus_b0` / `p14_mus_b1`** | **Chip RAM** (`chip_mod`) | `65 536 B` | Podwójny bufor DMA muzyki Paula (`2 × 32 768 B` @ `28 150 Hz`). |
| **`p14_sfx_b0`** | **Chip RAM** (`chip_mod`) | `16 384 B` | Bufor miksera SFX Paula (`AUD2`). |

## Uwaga o przepustowości pamięci na fizycznym THEA1200
Każda pojedyncza klatka `640×480` w pełnym potoku operuje na ponad **`1.2 MB`** danych:
- czyszczenie `zbuf_3d`: **`614 400 B`**
- zapis tła / `chunky_buf`: **`307 200 B`**
- konwersja `c2p_640x480_to_aga` (`Fast → Chip`): **`307 200 B` odczytu + `307 200 B` zapisu**

Stąd głównym priorytetem na `v2.0.6+` jest ograniczenie operacji pamięciowych na klatkę oraz optymalizacja pętli C2P i progów `LOD` dla fizycznego THEA1200.
