# Update van de Windows-ontwikkelomgeving

Deze wijziging verbetert uitsluitend de algemene installatie en ontwikkeltooling. De oorspronkelijke spelgerelateerde configuratie, runtime-afhankelijkheid, buildstappen en QA-scripts zijn niet inhoudelijk gewijzigd. De ZIP bevat niet de inhoud van het submoduleproject `ext/gbarecomp`: een GitHub-bronarchief bevat doorgaans geen uitgecheckte submodulebestanden.

## Gebruik

1. Pak de volledige ZIP uit in een normale Windows-map, of werk je bestaande Git-kloon bij.
2. Start **`Check-Toolchain.cmd`**. Als alle vereisten aanwezig zijn, wordt een tijdelijk C/SDL2-programma gecompileerd, gelinkt en uitgevoerd. Dit programma controleert de ontwikkelomgeving en gebruikt geen ROM of spelcode.
3. Bij ontbrekende onderdelen biedt **`Repair-Toolchain.cmd`** aan om de algemene vereisten te installeren. Voor elke installatie wordt om bevestiging gevraagd.
4. Is Visual Studio 2022 C++ niet aanwezig, installeer dan [Visual Studio 2022 Build Tools](https://aka.ms/vs/17/release/vs_buildtools.exe) met **Desktop development with C++**, MSVC v143 (x64/x86) en een Windows SDK.
5. Controleer opnieuw. Ook de bestaande eerste setupstap gebruikt de verbeterde controle.

De bestanden `toolchain-check.log` en `setup.log` worden in de projectmap geschreven. Een succesvolle controle heeft exitcode 0; een mislukte controle een andere exitcode.

## Verbeteringen

| Oorspronkelijk probleem | Verbetering |
|---|---|
| Verkeerde Visual Studio-versie kon geselecteerd worden | Controle op Visual Studio 2022, versiereeks 17.x, met de C++-toolset |
| CMake werd alleen op aanwezigheid gecontroleerd | Minimale versie 3.21 voor de VS 2022-generator |
| Bestaande proces-PATH kon verloren gaan | PATH behouden; normale Git/CMake-installaties en VS-CMake gedetecteerd |
| Een bestaande vcpkg-checkout zonder executable kon opnieuw gecloned worden | Hergebruik en bootstrap van een bestaande checkout, zonder andere bestanden te verwijderen |
| Alleen `SDL2.dll` werd geverifieerd | Controle op x64-DLL, importbibliotheek, headers en CMake-configuratie |
| Probleemdiagnose vereiste het starten van de normale setup | Losse check en repair |
| Geen onafhankelijke compileer-/linktest | Tijdelijk C/SDL2-testprogramma |
| Visual Studio-cache veroorzaakte een Git-fout | `.vs/` genegeerd en aanvullende controles op gegenereerde bestanden |

## Optionele parameters

Voer vanuit een normale Windows Command Prompt uit:

```bat
Check-Toolchain.cmd -SkipCompile
Check-Toolchain.cmd -VcpkgRoot "D:\Developer Tools\vcpkg"
Repair-Toolchain.cmd -VcpkgRoot "D:\Developer Tools\vcpkg"
Setup.cmd -VcpkgRoot "D:\Developer Tools\vcpkg" -VerifyToolchain
```

- `-SkipCompile`: alleen versies en bestanden controleren.
- `-VcpkgRoot`: kies expliciet de vcpkg-map; gebruik voor check en setup dezelfde locatie.
- `-VerifyToolchain`: voer ook tijdens de eerste setupstap de onafhankelijke C/SDL2-test uit. Die test staat standaard aan in de losse controle, niet in de bestaande setup.

Een expliciete vcpkg-locatie heeft voorrang, daarna de huidige omgevingsvariabele `VCPKG_ROOT`. Zonder instelling kiest de tool een bruikbare installatie of een map in het gebruikersprofiel.

De controle installeert niets. Repair verandert de systeem-PATH niet permanent, verwijdert geen geïnstalleerde pakketten en overschrijft geen niet-gerelateerde vcpkg-map. De batchwrappers gebruiken, zoals de oorspronkelijke setup, een PowerShell-instelling die alleen voor het geopende proces geldt. Controleer gedownloade scripts voordat je ze uitvoert.

## Extra hulpmiddelen in deze versie

- [Compilerproef voor GCC en Clang](examples/native-compiler-check/README.md): generieke C/C++20-proef, volledig los van het hoofdproject.
- `Check-Repository.cmd`: controleert welke bestanden Git volgt, zonder bestanden te verwijderen.
- [Ontwikkelcontroles op GitHub](docs/validatie.md): statische PowerShell-controle, synthetische tests, repositorycontrole en een native compilatieproef.

## Teststatus

Het eerdere onafhankelijke C/SDL2-voorbeeld is tijdens voorbereiding met de op Linux aanwezige SDL 2.32.4-bibliotheek uitgevoerd, met een minimale testheader voor die ene API. Dit was geen MSVC/Windows-test. De PowerShell-testbestanden zijn structureel gecontroleerd; de echte Windows-uitvoering moet op Windows of via GitHub Actions gebeuren.

De nieuwe validatiegegevens staan in [docs/validatie.md](docs/validatie.md). Geen van deze tests bevestigt volledige gameplaycompatibiliteit of geluidsuitvoer van de game.

Technische bronnen: [CMake VS 2022-generator](https://cmake.org/cmake/help/latest/generator/Visual%20Studio%2017%202022.html), [MSVC-installatie](https://learn.microsoft.com/en-us/cpp/overview/acquire-msvc), [vcpkg-integratie](https://learn.microsoft.com/en-us/vcpkg/users/buildsystems/cmake-integration/).
