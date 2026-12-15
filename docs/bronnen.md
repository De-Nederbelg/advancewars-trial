# Bronnen en nuttige resources

Dit overzicht bundelt de bronnen die nuttig zijn voor algemene GBA-recompilatie-architectuur, compilerkeuzes, installatie, vergelijkend onderzoek en repositorybeheer. Het is een **verwijzingsbundel**, geen verzameling van ROM's, gamecode of binaries.

## Projecten

| Naam | Bron | Waarom relevant |
|---|---|---|
| Onze fork | [De-Nederbelg/advancewars-trial](https://github.com/De-Nederbelg/advancewars-trial) | De lokale documentatie en ontwikkeltooling |
| Oorspronkelijke projectbasis | [sp00nznet/advancewars](https://github.com/sp00nznet/advancewars) | Upstream-status van de alpha-integratie |
| Algemene GBA-recompiler | [sp00nznet/gbarecomp](https://github.com/sp00nznet/gbarecomp) | Afzonderlijke toolchain en runtime, gebruikt door de projectbasis |
| Alternatieve frontend | [sergiomanzur/AW-Recompiled](https://github.com/sergiomanzur/AW-Recompiled) | C/C++20-frontend, backend-scheiding, ontwikkeltests |
| Bestaande releases | [AW-Recompiled Releases](https://github.com/sergiomanzur/AW-Recompiled/releases) | Documentatie en bestaande release-informatie, niet opgenomen in de fork |
| Alternatieve algemene runtime/toolkit | [JRickey/gba-recomp](https://github.com/JRickey/gba-recomp) | Rust-gebaseerde recompilatiearchitectuur |
| Emulator en referentie | [mGBA](https://github.com/mgba-emu/mgba) | Hardwaregedrag, testreferentie en onderscheid met statische recompilatie |
| Andere titel | [Eebit/aw2bhr](https://github.com/Eebit/aw2bhr) | Decompilatieonderzoek gericht op Advance Wars 2 en ARM/GBA |
| Historische referentie | [ketsuban/advancewars](https://github.com/ketsuban/advancewars) | Gearchiveerde upstream-verwijzing; geen broncode geïmporteerd |
| GBA-hardwaredocumentatie | [GBATEK](https://problemkaputt.de/gbatek.htm) | Algemene documentatie over GBA-hardware |

Een vergelijking met onderbouwde conclusies staat in [vergelijking.md](vergelijking.md).

## Algemene achtergrond

- [MonroeWorld: I Let AI Port an Xbox 360 Game to PC](https://www.youtube.com/watch?v=rojjkW74d-k): praktijkvoorbeeld waarbij bestaande tools en geautomatiseerde compileer- en foutanalysecirkels samen gebruikt worden. De maker verduidelijkt dat het voorbeeld om statische recompilatie gaat.
- [ReXGlue SDK](https://docs.rexglue.com/): algemeen Xbox 360-recompileeronderzoek. Xbox 360 gebruikt een andere architectuur dan de GBA; deze SDK is geen GBA-compiler.
- [CMake-generator voor Visual Studio 2022](https://cmake.org/cmake/help/latest/generator/Visual%20Studio%2017%202022.html): beschikbaar vanaf CMake 3.21.
- [C# en managed uitvoering](https://learn.microsoft.com/en-us/dotnet/standard/managed-execution-process) en [.NET Native AOT](https://learn.microsoft.com/en-us/dotnet/core/deploying/native-aot/): onderbouwen waarom een .NET SDK niet rechtstreeks de native C-toolchain vervangt.

## Ontwikkeltools

| Tool | Officiële bron |
|---|---|
| Windows C/C++ | [Visual Studio Build Tools 2022](https://aka.ms/vs/17/release/vs_buildtools.exe), [MSVC-installatie](https://learn.microsoft.com/en-us/cpp/overview/acquire-msvc) |
| Windows runtime | [Visual C++ Redistributable](https://learn.microsoft.com/en-us/cpp/windows/latest-supported-vc-redist/) |
| CMake | [Download](https://cmake.org/download/), [documentatie](https://cmake.org/cmake/help/latest/) |
| Ninja | [ninja-build.org](https://ninja-build.org/) |
| GCC en Clang op Windows | [MSYS2](https://www.msys2.org/), [omgevingen](https://www.msys2.org/docs/environments/), [CMake met MSYS2](https://www.msys2.org/docs/cmake/) |
| GCC UCRT64 | [GCC-pakket](https://packages.msys2.org/packages/mingw-w64-ucrt-x86_64-gcc), [CMake-pakket](https://packages.msys2.org/packages/mingw-w64-ucrt-x86_64-cmake), [Ninja-pakket](https://packages.msys2.org/packages/mingw-w64-ucrt-x86_64-ninja) |
| LLVM CLANG64 | [Clang-pakket](https://packages.msys2.org/packages/mingw-w64-clang-x86_64-clang), [CMake-pakket](https://packages.msys2.org/packages/mingw-w64-clang-x86_64-cmake), [Ninja-pakket](https://packages.msys2.org/packages/mingw-w64-clang-x86_64-ninja) |
| SDL2-/CMake-pakketten | [vcpkg](https://github.com/microsoft/vcpkg), [CMake-integratie](https://learn.microsoft.com/en-us/vcpkg/users/buildsystems/cmake-integration/), [SDL2](https://github.com/libsdl-org/SDL) |
| Rust | [rustup.rs](https://rustup.rs/), [Cargo-documentatie](https://doc.rust-lang.org/cargo/) |
| Python | [python.org](https://www.python.org/downloads/) |
| Git | [Git for Windows](https://git-scm.com/download/win), [gitignore-documentatie](https://git-scm.com/docs/gitignore) |
| GitHub Actions | [Workflow-syntax](https://docs.github.com/en/actions/reference/workflows-and-actions/workflow-syntax), [checkout v7.0.1](https://github.com/actions/checkout/releases/tag/v7.0.1) |

De [compilerproef](compilers.md) en [handleiding](handleiding.md) plaatsen deze hulpmiddelen in de juiste context.

## Aangeleverde bestanden en herkomst

De identiteit van de originele drie archieven is vastgelegd met bestandsgrootte en SHA-256 in het [machineleesbare bronmanifest](bronmanifest.json). De hashes verwijzen uitsluitend naar de aangeleverde projectarchieven, niet naar een persoonlijke ROM.

De archieven werden onderzocht en beschreven, maar staan zelf niet in deze fork. Dit voorkomt dubbele, grote bronnenmappen, veranderde licentievoorwaarden en onbedoelde distributie van binaries of gamegegevens.

De oorspronkelijke MIT-licentietekst van onze basis is behouden als [LICENSE](../LICENSE). AW-Recompiled vermeldt MIT voor het eigen project, en bevat mGBA en andere afhankelijkheden met eigen licenties. Bij JRickey/gba-recomp staan meerdere licenties vermeld. In het aangeleverde AW2-archief is geen afzonderlijk LICENSE-bestand gevonden. De toegangs- en gebruiksvoorwaarden voor elk project moeten afzonderlijk worden gecontroleerd.

Gecontroleerd op 15 december 2026. Projecten, versies en compatibiliteit kunnen nadien wijzigen. Dit overzicht bevat geen overgenomen gamecode, symbolenmaps, originele tekst, gamelevels, ROM-inhoud of nieuwe game-assets.
