# Handleiding: Windows-ontwikkelomgeving

Deze handleiding richt zich op de algemene installatie- en ontwikkeltools van de bestaande fork. De oorspronkelijke Engelstalige projectbeschrijving staat in [README.en.md](../README.en.md).

## 1. Ontwikkeltools versus runtime

Een C/C++-compiler is alleen nodig om broncode te compileren, niet om een reeds gecompileerde Windows-applicatie te starten. Een bestaande native executable kan wel runtime-DLL's nodig hebben.

| Doel | Vereisten |
|---|---|
| Bestaande Windows-build uitvoeren | Windows x64 en de runtimebibliotheken van die build |
| Huidige ontwikkelroute controleren | VS 2022/MSVC, CMake, Git, SDL2 via vcpkg |
| Alternatieve C/C++-compiler onafhankelijk testen | GCC/G++ of Clang/Clang++, optioneel CMake/Ninja |
| Voorkant in C# maken | .NET SDK, maar geen vervanging voor een native C/C++-backend |

## 2. Toolchain installeren en controleren

- [Visual Studio 2022 Build Tools](https://aka.ms/vs/17/release/vs_buildtools.exe): kies *Desktop development with C++*, MSVC v143 (x64/x86), Windows SDK en eventueel de CMake-component. Visual Studio Code is geen C/C++-compiler.
- [CMake](https://cmake.org/download/): versie 3.21 of hoger voor de gebruikte VS 2022-generator.
- [Git for Windows](https://git-scm.com/download/win).
- [vcpkg](https://github.com/microsoft/vcpkg): voor SDL2 in de vereiste x64-ontwikkelomgeving.

Gebruik vervolgens in de projectmap:

| Bestand | Doel |
|---|---|
| `Check-Toolchain.cmd` | Controleert versies, bibliotheken en een kleine native proef |
| `Repair-Toolchain.cmd` | Biedt aan ontbrekende algemene vereisten te installeren |
| `Setup.cmd` | Bestaande setup na de verbeterde toolchain-check |
| `Check-Repository.cmd` | Controleert de Git-index vóór je commit of push |

Open bij PATH-problemen een nieuwe Command Prompt. Een bestaande vcpkg-locatie kan je optioneel aangeven met `-VcpkgRoot`; zie de [toolchain-update](../TOOLCHAIN-UPDATE.md).

## 3. Veelvoorkomende fouten

| Fout of symptoom | Wat te controleren |
|---|---|
| `cmake` wordt niet gevonden | Installeer CMake of controleer de programmamap/PATH |
| Generator `Visual Studio 17 2022` ontbreekt | CMake 3.21+ en de VS 2022 C++-toolset |
| Een andere Visual Studio-hoofdversie wordt geselecteerd | Controleer dat VS 2022/v143 ook geïnstalleerd is |
| SDL2-DLL bestaat, maar de linker faalt | Controleer ook headers, importbibliotheek en CMake-configuratie; voer `Check-Toolchain.cmd` uit |
| vcpkg kan niet gecloned worden naar een bestaande map | Kies een geldige bestaande checkout of een nieuwe lege locatie; verwijder niet blindelings bestaande tools |
| Git meldt `Permission denied` voor een `.vsidx`-bestand | Laat de IDE-cache buiten Git; zie hieronder |
| Git waarschuwt over LF/CRLF | Dit is niet de oorzaak van een fatal error; de bestaande `.gitattributes` regelt scriptregeleinden |
| `MSVCP140.dll` of `VCRUNTIME140.dll` ontbreekt bij een voorgebouwde Windows-executable | Gebruik zo nodig de officiële [Visual C++ Redistributable x64](https://aka.ms/vc14/vc_redist.x64.exe); je hoeft daarvoor geen compiler te installeren |
| Het spel vertoont een compatibiliteitsfout terwijl de toolchain-check slaagt | Een compileertest zegt niets over de volledige gameplay of runtimecompatibiliteit |

### Visual Studio-cache

Wanneer Git vastloopt op een cachebestand in `.vs/`, sluit eventueel de IDE en zorg dat `.gitignore` de regel `.vs/` bevat. Als die bestanden al gevolgd worden door Git, verwijdert het volgende alleen hun registratie in de index:

```powershell
git rm -r --cached --ignore-unmatch -- .vs
git status --short
```

De bestanden blijven op je eigen computer staan. Controleer de status voordat je nieuwe bestanden staged.

## 4. Logs en diagnose

- `toolchain-check.log`: versies, gevonden paden, afhankelijkheden en resultaat van de losstaande compilerproef.
- `setup.log`: voortgang en foutmeldingen van de bestaande setup.
- `Check-Repository.cmd`: paden van bestanden die volgens het repo-beleid niet gevolgd horen te worden. De checker wijzigt geen Git-index of systeembestanden.

Deel alleen het relevante loggedeelte en verwijder persoonlijke paden/gegevens indien nodig. Deel geen ROM, gegenereerde spelcode of saves om een installatieprobleem te laten onderzoeken.

## 5. Alternatief zonder het Visual Studio C++-workload

Volg de [alternatieve compilerhandleiding](compilers.md) om een algemene GCC- of Clang-opstelling te testen. De proef in deze repo genereert geen spelcode en staat los van de bestaande MSVC-hoofdroute.

## 6. Bestaande GitHub-kloon bijwerken

Kopieer nieuwe en gewijzigde projectbestanden in je bestaande repository, waarbij je je verborgen `.git`-map en eigen werk behoudt. Voer de [Git-publicatiecontrole](../CONTRIBUTING.md) uit. Herinitialiseer niet je repository en gebruik geen geforceerde push voor een gewone update.
