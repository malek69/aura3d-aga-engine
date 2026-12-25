**Nawigacja:** [Strona Główna](Home.md) | [Moduły](Modules.md) | [Stałe & Rejestry](Constants.md) | [Struktura](Structure.md) | [Indeks API](API-Reference.md) | [Architektura](Architecture.md) | [Dystrybucja .HDF](Distribution-HDF.md)

---

# aura3d-aga-engine — Encyklopedia Techniczna

| Statystyka | Wartość |
|---|---|
| **Katalog projektu** | `/home/malek69/aura3d-aga-engine` |
| **Pliki projektu** | **169** |
| **Moduły kodu** | **75** |
| **Funkcje / Etykiety API** | **802** |
| **Stałe sprzętowe (`equ`)** | **78** |

## Spis rozdziałów Wiki
* **[Przegląd modułów kodu (`Modules.md`)](Modules.md)** — opis każdego pliku źródłowego i jego roli
* **[Stałe i adresy sprzętowe (`Constants.md`)](Constants.md)** — definicje `equ` i rejestrów
* **[Pełny Indeks API (`API-Reference.md`)](API-Reference.md)** — wszystkie 802 procedur z podglądem kodu
* **[Drzewo plików (`Structure.md`)](Structure.md)** — kompletna lista plików
* **[Architektura Silnika (`Architecture.md`)](Architecture.md)** — tryby THEA1200 Bare-Metal AGA i potok klatki
* **[Dystrybucja `.HDF` (`Distribution-HDF.md`)](Distribution-HDF.md)** — bootowalne obrazy FFS dla THEA1200 (PL/EN)

---

> **Dokumentacja techniczna Wiki:** [docs/wiki/Home.md](docs/wiki/Home.md) | [Architektura](docs/wiki/Architecture.md) | [Moduły](docs/wiki/Modules.md) | [API Reference](docs/wiki/API-Reference.md)

<p align="right"><strong>Polski</strong> | <a href="README_EN.md">English</a> | <a href="CHANGELOG.md">Changelog (PL)</a> | <a href="CHANGELOG_EN.md">Changelog (EN)</a></p>

<div align="center">
  <img src="docs/logo_v2.png" alt="AURA-3D AGA Engine" width="520" />
  <h1>AURA-3D AGA Engine v2.0.4</h1>
  <p><strong>Bare-metalowy, zunifikowany silnik 3D AGA dla Commodore Amiga 1200 (MC68040) oraz THEA1200 — natywne 640×480 Non-Interlaced (256 kolorów)</strong></p>
  <p>
    <a href="https://https://github.com/releases/aura3d_demo_v2_AGA_THEA1200.lha">Pobierz v2.0.3 .LHA (THEA1200 / A1200)</a> &bull;
    <a href="https://https://github.com/releases/aura3d_demo_v2_AGA_THEA1200_FSUAE.zip">Pobierz v2.0.3 FS-UAE .ZIP</a> &bull;
    <a href="CHANGELOG.md">Historia Zmian</a>
  </p>
</div>

---

## Pokaz Technologiczny Silnika v2.0.4 (`640×480 Non-Interlaced AGA`)

**Natywny tryb AGA `640×480` Non-Interlaced (8 bitplanów = 256 kolorów)** • **Systemowy HAL (`OpenScreenTagList` + `AllocScreenBuffer`) bez blokowania AmigaDOS** • **16-bitowy Z-Bufor (`614 400 B`)** • **Mapowanie tekstur 64×64 UV + Environment Mapping** • **128 gwiazd 3D z testem głębi Z** • **4-kanałowe audio ProTracker `.MOD` (50 Hz VBL)**

| 1. Tytanowo-Złoty Węzeł Trefoil 3D | 2. Myśliwiec *Aether Falcon 3D* | 3. Pierścień Reaktora + 2 Rdzenie | 4. Węzeł Trefoil + Orbitujące Rdzenie (Z-Buffer) |
| :---: | :---: | :---: | :---: |
| <img src="docs/v2_showcase_1.png" width="210"> | <img src="docs/v2_showcase_2.png" width="210"> | <img src="docs/v2_showcase_3.png" width="210"> | <img src="docs/v2_showcase_4.png" width="210"
