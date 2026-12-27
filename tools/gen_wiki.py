#!/usr/bin/env python3
import pathlib, re

NAV = (
    "**Nawigacja:** [Strona Główna](Home.md) | [Architektura](Architecture.md) | "
    "[Mapa Pamięci](Memory-Map.md) | [AGA & Paula](Hardware-AGA-Paula.md) | [Budowanie & WHDLoad](Build-and-WHDLoad.md) | "
    "[Moduły](Modules.md) | [Stałe & Rejestry](Constants.md) | "
    "[Struktura](Structure.md) | [Indeks API](API-Reference.md)\n\n---\n\n"
)


def generate():
    root = pathlib.Path(__file__).resolve().parent.parent
    wiki = root / "docs" / "wiki"
    wiki.mkdir(parents=True, exist_ok=True)
    skip = {".git", "__pycache__", "releases", "build", "packs"}

    cat, mods, consts, files = {}, [], [], []
    tot_api = 0
    for p in sorted(root.rglob("*")):
        if any(x in skip for x in p.parts) or not p.is_file():
            continue
        rel = str(p.relative_to(root))
        files.append(rel)
        if p.suffix not in (".s", ".i", ".py"):
            continue
        text = p.read_text(errors="ignore")
        lines = text.splitlines()
        mods.append((rel, len(lines)))
        it = []
        for idx, l in enumerate(lines, 1):
            m = re.match(r"^(?:def\s+|class\s+)?([a-zA-Z_][a-zA-Z0-9_]*)\s*(?:\([^)]*\))?:\s*(?:(?:#|;)\s*(.*))?$", l)
            if m and not m.group(1).startswith("."):
                it.append((idx, m.group(1), (m.group(2) or "Procedura modulu").strip()))
            mc = re.match(r"^([A-Z][A-Z0-9_]{2,})\s+equ\s+(.+)$", l.strip())
            if mc:
                consts.append((rel, idx, mc.group(1), mc.group(2).strip()))
        if it:
            cat[rel] = it
            tot_api += len(it)

    # API-Reference.md
    api = [NAV, f"# Indeks Funkcji API ({tot_api})\n\n"]
    for r, it in cat.items():
        api.append(
            f"## {r} ({len(it)})\n\n| Linia | Funkcja | Opis |\n|---:|---|---|\n"
            + "".join(
                f"| [{ln}](code://{r}:{ln}) | **{nm}** | {ds.replace(chr(124), chr(47))} |\n"
                for ln, nm, ds in it
            )
            + "\n"
        )
    (wiki / "API-Reference.md").write_text("".join(api), encoding="utf-8")

    # Modules.md
    mtxt = [NAV, f"# Przegląd Modułów Kodu ({len(mods)})\n\n| Plik | Linii |\n|---|---:|\n"]
    for rel, ln in mods:
        mtxt.append(f"| `{rel}` | {ln} |\n")
    (wiki / "Modules.md").write_text("".join(mtxt), encoding="utf-8")

    # Constants.md
    ctxt = [NAV, f"# Stałe i Rejestry (`equ`: {len(consts)})\n\n| Plik | Linia | Stała | Wartość |\n|---|---:|---|---|\n"]
    for rel, ln, nm, val in consts:
        ctxt.append(f"| `{rel}` | {ln} | `{nm}` | `{val.replace(chr(124), chr(47))}` |\n")
    (wiki / "Constants.md").write_text("".join(ctxt), encoding="utf-8")

    # Structure.md
    stxt = [NAV, f"# Drzewo Plików ({len(files)})\n\n```text\n" + "\n".join(files) + "\n```\n"]
    (wiki / "Structure.md").write_text("".join(stxt), encoding="utf-8")

    # Home.md
    htxt = (
        NAV
        + "# aura3d-aga-engine — Encyklopedia Techniczna (`v2.0.5`)\n\n"
        + "| Statystyka | Wartość |\n|---|---|\n"
        + f"| **Pliki projektu** | **{len(files)}** |\n"
        + f"| **Moduły kodu (`.s`/`.i`/`.py`)** | **{len(mods)}** |\n"
        + f"| **Funkcje / Etykiety API** | **{tot_api}** |\n"
        + f"| **Stałe sprzętowe (`equ`)** | **{len(consts)}** |\n\n"
        + "## Spis rozdziałów Wiki\n"
        + "* **[Architektura Silnika (`Architecture.md`)](Architecture.md)** — modularny potok 3D, scena, fizyka, AI, kamera i przepływ klatki\n"
        + "* **[AGA i Audio Paula (`Hardware-AGA-Paula.md`)](Hardware-AGA-Paula.md)** — tryb `640×480` bare-metal, `BPLCON3`, bezprzerwaniowe DMA `AUD0–AUD3`\n"
        + "* **[Mapa Pamięci (`Memory-Map.md`)](Memory-Map.md)** — bufory Fast RAM / Chip RAM i analiza przepustowości na THEA1200\n"
        + "* **[Budowanie, zależności i dlaczego WHDLoad to zło (`Build-and-WHDLoad.md`)](Build-and-WHDLoad.md)** — wymagane narzędzia, komendy budowania i uzasadnienie dla `.hdf` zamiast WHDLoad\n"
        + "* **[Przegląd Modułów (`Modules.md`)](Modules.md)** — pełna lista modułów źródłowych\n"
        + "* **[Stałe i Rejestry (`Constants.md`)](Constants.md)** — wszystkie definicje `equ`\n"
        + f"* **[Pełny Indeks API (`API-Reference.md`)](API-Reference.md)** — wszystkie {tot_api} procedur\n"
        + "* **[Drzewo Plików (`Structure.md`)](Structure.md)** — kompletna lista plików repozytorium\n\n"
        + "## Szybkie linki projektu\n"
        + "* [README (PL)](../../README.md) | [README (EN)](../../README_EN.md)\n"
        + "* [CHANGELOG (PL)](../../CHANGELOG.md) | [CHANGELOG (EN)](../../CHANGELOG_EN.md)\n"
        + "* [ROADMAP (PL)](../../ROADMAP.md) | [ROADMAP (EN)](../../ROADMAP_EN.md)\n"
    )
    (wiki / "Home.md").write_text(htxt, encoding="utf-8")

    print(f"WIKI OK: {len(mods)} modulow, {tot_api} procedur, {len(consts)} stalych w {wiki}")


if __name__ == "__main__":
    generate()
