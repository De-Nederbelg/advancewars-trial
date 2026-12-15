#!/usr/bin/env python3
"""Spelonafhankelijke Git-indexcontrole; leest geen bestandsinhoud.

SPDX-License-Identifier: MIT
"""
from __future__ import annotations

import argparse
import os
from pathlib import Path, PurePosixPath
import re
import subprocess
import sys
from dataclasses import dataclass
from typing import Iterable


# Categorieën volgen het publicatiebeleid van deze onderzoeksrepository.
# Legitieme originele code en documentatie (waaronder PNG-documentatie) blijven
# toegelaten. Dit is geen scanner van inhoud, geheimen of Git-geschiedenis.
LOCAL_DIRS = frozenset({
    ".vs", ".venv", "__pycache__", ".pytest_cache",
    "build", "build-farm", "gen", "game", "out", "dist", "scratch"
})
LOCAL_SUFFIXES = frozenset({
    ".gba", ".gb", ".gbc", ".nds", ".rom", ".bin",
    ".sav", ".eep", ".srm", ".ss", ".state", ".awr",
    ".exe", ".dll", ".lib", ".a", ".so", ".dylib", ".obj", ".o",
    ".pdb", ".elf", ".exp", ".ilk", ".msi", ".msix",
    ".zip", ".7z", ".rar",
    ".vsidx", ".suo", ".user", ".userosscache", ".pyc",
    ".log", ".ppm", ".bmp", ".mp4", ".oamlog", ".ppu",
    ".pfx", ".p12",
})
DUMMY_ENV_NAMES = frozenset({".env.example", ".env.sample", ".env.template"})


@dataclass(frozen=True)
class IndexEntry:
    mode: str
    stage: int
    path: str


class RepositoryError(RuntimeError):
    pass


def parse_index(data: bytes) -> list[IndexEntry]:
    """Parseert git ls-files --stage -z, inclusief spaties/tabtekens in paden."""
    entries: list[IndexEntry] = []
    for record in data.split(b"\0"):
        if not record:
            continue
        metadata, sep, path = record.partition(b"\t")
        fields = metadata.split()
        if not sep or not path or len(fields) != 3:
            raise RepositoryError("Onverwachte uitvoer van git ls-files.")
        mode, _object_id, stage = fields
        try:
            entries.append(
                IndexEntry(mode.decode("ascii"), int(stage), os.fsdecode(path))
            )
        except (UnicodeError, ValueError) as exc:
            raise RepositoryError("Ongeldige Git-indexmetadata.") from exc
    return entries


def blocked_reason(path: str) -> str | None:
    """Controleert uitsluitend de bestandsnaam en mapdelen (geen inhoud)."""
    p = PurePosixPath(path.replace("\\", "/"))
    parts = tuple(part.casefold() for part in p.parts)
    if not parts:
        return None
    # Controleer ook het laatste deel: een gitlink kan een map voorstellen.
    for index, part in enumerate(parts):
        if part in LOCAL_DIRS or (index < len(parts) - 1 and part.startswith("recomp_")):
            return "lokale runtime-, IDE- of buildmap"
    name = parts[-1]
    if name in {"id_rsa", "id_ed25519"}:
        return "mogelijke lokale sleutel"
    if (name == ".env" or name.startswith(".env.")) and name not in DUMMY_ENV_NAMES:
        return "lokaal omgevingsbestand"
    if p.suffix.casefold() in LOCAL_SUFFIXES:
        return "uitgesloten bestandstype (data, binary, cache of archief)"
    # Versioned shared libraries and state snapshots are also local outputs.
    if re.search(r"\.so(?:\.\d+)+$", name) or ".state." in name:
        return "versiegebonden runtime- of snapshotbestand"
    return None


def violations(entries: Iterable[IndexEntry]) -> list[tuple[str, str]]:
    # Meerdere stages bij een merge mogen geen dubbele meldingen opleveren.
    found: dict[str, str] = {}
    for entry in entries:
        reason = blocked_reason(entry.path)
        if reason is not None:
            found.setdefault(entry.path, reason)
    return sorted(found.items(), key=lambda item: (item[0].casefold(), item[0]))


def read_git_index(root: Path) -> list[IndexEntry]:
    """Leest de huidige index; module-inhoud en Git-objecten worden niet gelezen."""
    root = root.resolve()
    try:
        top = subprocess.run(
            ["git", "-C", str(root), "rev-parse", "--show-toplevel"],
            stdout=subprocess.PIPE,
            stderr=subprocess.PIPE,
            check=False,
        )
    except FileNotFoundError as exc:
        raise RepositoryError("Git is niet geïnstalleerd of niet beschikbaar in PATH.") from exc
    if top.returncode:
        raise RepositoryError(
            "Dit is geen Git-kloon. Gebruik de controle in de hoofdmap van je bestaande repository."
        )
    repo = Path(os.fsdecode(top.stdout.rstrip(b"\r\n"))).resolve()
    if repo != root:
        raise RepositoryError(
            "De opgegeven map is niet de hoofdmap van de repository."
        )
    data = subprocess.run(
        ["git", "-C", str(root), "ls-files", "--stage", "-z"],
        stdout=subprocess.PIPE,
        stderr=subprocess.PIPE,
        check=False,
    )
    if data.returncode:
        raise RepositoryError(
            "Git kon de index niet lezen: "
            + os.fsdecode(data.stderr).strip()
        )
    return parse_index(data.stdout)


def main(argv: list[str] | None = None) -> int:
    parser = argparse.ArgumentParser(
        description="Controleer de gevolgde bestandspaden op lokale of niet te publiceren data."
    )
    parser.add_argument(
        "--root", type=Path, default=Path(__file__).resolve().parents[1],
        help="Hoofdmap van de Git-repository (standaard de projectmap).",
    )
    args = parser.parse_args(argv)
    try:
        entries = read_git_index(args.root)
    except (OSError, RepositoryError) as exc:
        print(f"Controle kon niet worden uitgevoerd: {exc}", file=sys.stderr)
        return 2
    found = violations(entries)
    print(f"Git-index gecontroleerd: {len(entries)} padvermelding(en).")
    if found:
        print("Controle mislukt: de volgende paden horen niet in deze repository:")
        for path, reason in found:
            # Alleen het pad, niet de inhoud. repr escaped control characters.
            print(f"  - {path!r}: {reason}")
        print("Controleer de Git-status. Er zijn geen bestanden of indexitems verwijderd.")
        return 1
    print("OK: geen uitgesloten lokale data, binaries of caches in de gevolgde paden.")
    print("Dit is geen inhouds-, geheimen- of geschiedeniscontrole.")
    return 0


if __name__ == "__main__":
    raise SystemExit(main())
