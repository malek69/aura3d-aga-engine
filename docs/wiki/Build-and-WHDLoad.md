**Nawigacja:** [Strona Główna](Home.md) | [Architektura](Architecture.md) | [Mapa Pamięci](Memory-Map.md) | [AGA & Paula](Hardware-AGA-Paula.md) | [Budowanie & WHDLoad](Build-and-WHDLoad.md) | [Moduły](Modules.md) | [Stałe & Rejestry](Constants.md) | [Struktura](Structure.md) | [Indeks API](API-Reference.md)

---

# Budowanie projektów, zależności i dlaczego WHDLoad to zło

## 1. Dlaczego WHDLoad to zło (w projektach bare-metal 3D)

Dla nowych, dużych projektów **bare-metal 3D** na **Amiga AGA / THEA1200** (gdzie sami piszemy silnik w czystym asemblerze M68k) **WHDLoad jest zbędnym narzutem i źródłem problemów**, a nie ułatwieniem:

- **Limity `resload_Relocate` na duże `HUNK_BSS`:** relokator w miejscu nie radzi sobie dobrze z wielosekcyjnymi plikami `HUNK_EXE` zawierającymi duże sekcje `HUNK_BSS` (`> 256 KB`), co przy Z-buforach (`640×480×16 bit = 614 400 B`) i buforach 3D od razu staje się przeszkodą.
- **Konieczność utrzymywania warstwy emulacji (`whd_*_emu.i`) i slave'a:** zamiast uruchamiać czysty plik wykonywalny z AmigaOS, trzeba utrzymywać osobnego slave'a (`engine/whdload_slave.s`), uważać na brak instrukcji uprzywilejowanych (`movec` na `VBR`, `CACR`, `MMU`) oraz pilnować zgodności z flagami `-no-opt` / `-kick1hunks`.
- **Pułapki przerwań i timingów:** obsługa przerwań VBL/CIA-A oraz rejestrów timingowych pod WHDLoad regularnie generuje trudne do diagnozowania błędy, które w ogóle nie występują na czystym bootowalnym obrazie `.hdf`.
- **Ograniczenia `ExpMem` na THEA1200:** sztywna alokacja `ws_ExpMem` (np. `6–7.5 MB`) wymusza ręczne pilnowanie, żeby bufory audio/danych nie wyszły poza `ExpMem` i nie nadpisały `resload`.
- **Zerowy zysk dla własnego oprogramowania:** WHDLoad powstał do ratowania starych, zamkniętych gier z dyskietek. Dla własnego silnika i gry lepszym, szybszym i przewidywalnym formatem dystrybucji jest **bootowalny obraz `.hdf` (FFS + RDB)** z `S/startup-sequence` (`stack 65536`) oraz archiwum **`_FSUAE.zip`**.

> **W skrócie:** w projektach na **Aura3D** podstawowym i zalecanym celem jest **bootowalny `.hdf` (THEA1200)** i **`_FSUAE.zip` (emulatory)**. Paczki `.lha` / WHDLoad są utrzymywane wyłącznie jako opcja poboczna (w projektach takich jak *Astral Frontier: Solaris AGA* budowanie `.lha` zostało wstrzymane).

---

## 2. Wymagane zależności

### Narzędzia systemowe (CLI)
| Narzędzie | Do czego służy | Wymagane? |
|---|---|---|
| **`vasmm68k_mot`** | Asembler Motorola M68k (generuje `HUNK_EXE` i `.slave`) | **Tak** |
| **`python3`** | Skrypty budowania i generator assetów / wiki | **Tak** |
| **`xdftool`** (`amitools`) | Tworzenie i formatowanie partycji FFS oraz wgrywanie plików do obrazu | **Tak** (dla `.hdf`) |
| **`rdbtool`** (`amitools`) | Tworzenie bootowalnego obrazu dysku RDB `.hdf` | **Tak** (dla `.hdf`) |
| **`lha`** | Pakowanie archiwów WHDLoad `.lha` | Opcjonalnie (tylko dla `.lha`) |
| **`fs-uae`** / **`amiberry`** | Testowanie gotowych obrazów `.hdf` i `_FSUAE.zip` | Opcjonalnie (do uruchamiania) |

### Pakiety Pythona (narzędzia pomocnicze)
- **`Pillow`** (`PIL`) — wymagany przez `tools/png_to_aga.py` do konwersji obrazów PNG na format AGA.
- **`numpy`** — wymagany przez `tools/mod_synth.py` do syntezy modułów audio.

Samo budowanie obrazów przez `tools/build_both_demos.py` korzysta wyłącznie ze standardowej biblioteki Pythona oraz narzędzi CLI (`vasmm68k_mot`, `xdftool`, `rdbtool`, `lha`).

---

## 3. Jak budować projekty Aura3D

### A. Główny skrypt budujący (`tools/build_both_demos.py`)

Obsługuje dwa dema (`showcase`, `battle`) oraz trzy profile CPU (`standard` = `68020`, `thea1200` = `68040`, `060` = `68060`):

```bash
# Battle Cinematic dla THEA1200 (.hdf + _FSUAE.zip + .lha)
python3 tools/build_both_demos.py --demo battle --profile thea1200

# Battle Cinematic dla wszystkich profili CPU (020, THEA1200, 060)
python3 tools/build_both_demos.py --demo battle --profile all

# Wszystkie dema i wszystkie profile
python3 tools/build_both_demos.py --demo all --profile all
```

Gotowe paczki trafiają do katalogu `releases/`:
- `Aura3D_Battle_AGA_<PROFIL>.hdf` — bootowalny obraz dysku RDB/FFS (9 MB, `S/startup-sequence` z `stack 65536`)
- `Aura3D_Battle_AGA_<PROFIL>_FSUAE.zip` — rozpakowana struktura katalogów dla emulatorów
- `Aura3D_Battle_AGA_<PROFIL>.lha` — archiwum WHDLoad (poboczne)

### B. Pozostałe skrypty budowania w `tools/`
- `tools/build_demo.py` — budowanie pojedynczego dema z wcześniejszym wygenerowaniem tablic (`gen_recip_table.py`, `gen_phong_lut.py`).
- `tools/build_fs2.py` — starszy skrypt budowania *FreeSpace 2 / Astral Frontier* z poziomu repozytorium silnika (aktualny build gry znajduje się w repozytorium `freespace2-thea1200`).

### C. Ręczne składanie własnego projektu na silniku Aura3D

Minimalne wywołanie `vasmm68k_mot` dla projektu używającego `engine/`:

```bash
vasmm68k_mot -m68040 -DFULL_RES -Fhunkexe -nosym \
  -I. -I/sciezka/do/aura3d-aga-engine/engine \
  main.s -o releases/MOJ_PROJEKT
```

- Dla czystego **A1200 (`MC68020`)**: zmień `-m68040` na `-m68020`.
- Dla **`MC68060`**: użyj `-m68060 -DFULL_RES -DM68060`.
- Dla uruchamiania w **AmigaOS / `.hdf`**: w `S/startup-sequence` ustaw co najmniej `stack 65536` przed uruchomieniem pliku wykonywalnego.
