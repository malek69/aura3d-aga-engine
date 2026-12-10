# AURA-3D AGA Engine (`v2.0.0`) — Modular 640×480 3D Engine for Amiga 1200 / THE A1200

Modułowy silnik renderowania 3D w czasie rzeczywistym napisany w czystym asemblerze **MC68040** dla **Amigi 1200 (AGA)** oraz **THE A1200**.

## Kluczowe cechy v2.0.0
* **Natywne `640×480 Non-Interlaced` (8 bitplanów, 256 kolorów AGA):** Płynny obraz bez przeplotu dzięki `AllocScreenBuffer` i superskalarnemu konwerterowi `c2p_640x480_to_aga`.
* **Mapowanie tekstur 64×64 UV + 16-bitowy Z-Buffer (`engine/aura3d_v2.i`):** Rasteryzacja trójkątów bez dzielenia w pętlach wewnętrznych (`recip_table_32.bin`), pełne zasłanianie przecinających się brył 3D oraz pole 128 gwiazd 3D z testem głębi Z.
* **Wspólny rdzeń HAL & IPC z `amiga1200-vector-engine`:** Współdzieli 7 hermetycznych modułów (`engine_ipc.i` v2.0, `gfx_engine.i`, `c2p_chunky.i`, `fast_clear.i`, `disk_loader.i`, `vector_engine_unified.i`, `hp_meshes.i`).
* **4-aktowy pokaz technologiczny (`demo_v1/`):**
  1. Tytanowo-złoty **Węzeł Trefoil 3D** (672 teksturowane trójkąty).
  2. Myśliwiec kosmiczny **Aether Falcon 3D** z płytami pancerza i dyszami plazmowymi.
  3. **Pierścień Reaktora 3D** z dwoma orbitującymi rdzeniami energetycznymi w Z-Buforze.
  4. Złożona scena orbitalna z 128 gwiazdami 3D i muzyką ProTracker `.MOD`.

## Budowanie paczki `.lha` (THE A1200) i `.zip` (FS-UAE)
```bash
python3 tools/gen_aura_showcase.py
python3 tools/build_demo.py --profile thea1200
```
