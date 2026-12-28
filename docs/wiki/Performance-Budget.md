# Budżet Wydajności, Zasobów i Zależności (`v2.0.9-battle`)

> Dokumentacja oparta na **rzeczywistych pomiarach na fizycznym THEA1200 (`640×480`, 256 kolorów AGA, `50 Hz` PAL)** oraz na aktualnym kodzie `engine/aura3d_*.i` i `demo_battle/main.s`.

---

## 1. Zmierzone wyniki (punkty odniesienia)

| Scenariusz | Czas klatki | FPS (THEA1200) | Uwagi |
| :--- | ---: | ---: | :--- |
| **Samo tło (Astral Frontier)** | **`20,4 ms`** | **`49 FPS`** | Twardy sufit `50 Hz` PAL |
| **`Aura3D Battle Cinematic` (`v2.0.8-battle`)** | `~83–111 ms` | `9–12 FPS` | Start przed optymalizacjami |
| **`Aura3D Battle Cinematic` (`v2.0.9-battle`)** | **`~58,8 ms`** | **śr. `17 FPS`** | Chwilowe `10 FPS`; **`50 FPS` w Amiberry** |
| **`Aura3D Battle Cinematic` w `FS-UAE` (`68040 JIT`)** | `~83–100 ms` | `10–12 FPS` | Stary `v2.0.8`: `08–10 FPS` |
| **`Astral Frontier` Techdemo (`v2.0.9`)** | `~83,3 ms` | **śr. `12 FPS`** | `16` czerwony / `10` niebieski / `08` start |

---

## 2. Budżet jednej klatki — co ile procent zjada

> Czasy całkowite są **zmierzone na THEA1200**. Rozbicie *wewnątrz* bazy i potoku 3D jest **szacunkiem** wynikającym z różnic między pomiarami i liczby instrukcji w kodzie.

| Kolejność | Etap w `demo_battle/main.s` | Co robi | Typowy udział (`~59 ms`) | Od czego zależy |
| :---: | :--- | :--- | ---: | :--- |
| **1.** | `a3d_ai_step`, `a3d_phys_step` | AI i fizyka `6` encji | **~2%** | Liczba żywych statków (`6`) |
| **2.** | `clear_chunky_win` + `clear_zbuf_win` | Czyszczenie tylko okna `y = 48..431` (`384` linii) | **~10%** | Stała (`-20%` względem `480`) |
| **3.** | `aura3d_draw_starfield` | `128` gwiazd 3D z paralaksą 6DoF | **~2%** | Liczba gwiazd |
| **4.** | **Potok 3D (`battle_draw_all_entities`)** | `transform_and_project_verts` + `draw_mesh_v2` + `draw_uv_z_tri` / `2×2` | **~75–80%** | Liczba trójkątów, `LOD`, pokrycie ekranu, overdraw |
| **5.** | `battle_draw_fire` + `aura3d_update_draw_particles` | Lasery myśliwców, działa `CAPITAL`, krótkie błyski | **~3–5%** | Liczba aktywnych wiązek i cząsteczek |
| **6.** | `c2p_win_384_to_aga` (`c2p_640x480_to_aga` tylko gdy `demo_hud_dirty > 0`) | Konwersja chunky → 8 bitplanów AGA | **~10–12%** | Stała (`-20%` bez brudnego HUD-a) |

### Rozbicie potoku 3D (~75–80% klatki)

| Etap w silniku | Szac. udział w 3D | Co robi |
| :--- | ---: | :--- |
| `transform_and_project_verts` (`engine/aura3d_math.i`) | **~15–25%** | Macierz obiektu + pętla per-vertex (`a4/a5/a6` bez stosu, wczesny `Z_NEAR`, `recip_table_32` bez `divs.w`). |
| `draw_mesh_v2` (`engine/aura3d_mesh.i`) | **~20–30%** | `Z-near`, `unsigned guard-band [-64..703]×[-64..447]`, `guard (0,0)`, pole 2D, `base_shade` + odległość `4200/6500` (zero `6× muls.w`). |
| `scan_uvz_edge` (`engine/aura3d_raster.i`) | **~10–15%** | Interpolacja krawędzi trójkąta. |
| Fillrate `.px_lp` / `.s2_px_lp` (`engine/aura3d_raster.i`) | **~35–45%** | Z-test + tekstura `128×128` + `shade_lut_v2` (od `sz0 >= 12000` bloki **`2×2`**). |

---

## 3. Co od czego zależy

```mermaid
flowchart LR
    A["LOD (LOD0 / LODM / LOD1)\ni prog duzych okretow (5000)"] --> B["Wierzcholki\n(aura3d_math.i)"]
    A --> C["Trojkaty\n(aura3d_mesh.i, dwustronny Z-Buffer)"]
    B --> C
    C --> D["Fillrate + overdraw\n(.px_lp / bloki 2x2)"]
    E["Okno 384 linii\n(clear + C2P)"] --> F["Calkowity czas klatki\n(FPS = 1000 / ms)"]
    D --> F
```

---

## 4. Budżet pamięci (`demo_battle`, z builda `vasm`)

| Sekcja / bufor | Rozmiar | Przeznaczenie |
| :--- | ---: | :--- |
| `code` | `~36 KB` | Kod maszynowy M68k |
| `fs2_meshes` | `~343 KB` | Siatki 3D (`LOD0`/`LODM`/`LOD1`) |
| `fastram_zbuf` (`zbuf_3d`) | `~654 KB` | 16-bitowy Z-Buffer `640×480` |
| `chip_spr` | `~615 KB` | Bitplany / sprite'y AGA w ChipRAM |
| `chip_mod` | `~201 KB` | Muzyka `demo_tune.mod` w ChipRAM |
| `chunky_buf` | `~307 KB` | Bufor chunky `640×480` |
| `v2_edge_buf` | `~19 KB` | Krawędzie rasteryzatora (`480×40` B) |
| `v2_proj_buf` | `~12 KB` | Zrzutowane wierzchołki (`2048` w.) |

---

## 5. Zasady stabilności (nie łamać)

1. **Dwustronny Z-Buffer zostaje** — siatki są *non-manifold*, jednostronny culling otwiera dziury.
2. **Nie wracać do `fs2_mara_lod1`** (`94` tr., `37%` otwartych krawędzi) — używamy `fs2_mara_lodm` (`330` tr.).
3. **`lea v2_tri_pkt,a4`** przed `jsr draw_uv_z_tri` jest obowiązkowe (bez niego czarny ekran).
4. **Bezpiecznik `pt_ready`** w `engine/pt_player.i` oraz bezpieczne `tst.w v2_uv_anim_u/v` eliminują wyścig `AddIntServer` ↔ `pt_init` i resety pod `JIT=8192`.
5. **`.flat_span_y` wyłączona** (`a3d_flat_dist = 32767`) do czasu osobnego testu.
