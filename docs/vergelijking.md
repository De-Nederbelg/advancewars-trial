# Vergelijking van de onderzochte projecten

Analyse van de op 15 december 2026 aangeleverde archieven. Bestandsgrootte, aanwezige bestanden, documentatie, CMake-configuratie en de importtabel van de Windows-executable zijn gecontroleerd. De binaries zijn niet uitgevoerd en gameplayclaims zijn niet onafhankelijk opnieuw getest.

## 1. Overzicht

| Project / bestand | Inhoud | Techniek | Windows-build |
|---|---|---|---|
| Onze basis: sp00nznet/advancewars + lokale wijzigingen | Projectconfiguratie, scripts en ontwikkeltooling | C, statische recompilatie met afzonderlijke toolkit | Alpha volgens upstream |
| `advance-wars-v0.1b-windows.zip` | Vier bestanden: executable, INI-configuratie, README en LICENSE | Voorgecompileerde native desktopapplicatie; standaard mGBA-core | Bestaande x64-executable |
| `AW-Recompiled-main.zip` | C/C++20-bronproject, mGBA-bronnen, Rust-bridge, tests en scripts | Verwisselbare mGBA- of recomp-backend | CMake/Ninja of Visual Studio |
| `aw2bhr-main.zip` | Gedeeltelijke GBA-decompilatie van Advance Wars 2 | ARM-assembly, C en historische GBA-toolchain | Geen Windows-port |

De eerste twee AW-Recompiled-archieven horen bij hetzelfde project; het ene is een bestaande Windows-release, het andere een broncodearchief.

## 2. Voorgecompileerde AW-Recompiled-release

De meegeleverde `advance-wars-native.exe` is een 64-bit Windows-PE-executable (x86-64). De ZIP bevat geen compiler, Rust-host-DLL of andere externe game-DLL. De tijdens inspectie zichtbare directe imports omvatten onder meer:

- `MSVCP140.dll`
- `VCRUNTIME140.dll` en `VCRUNTIME140_1.dll`
- Windows-systeembibliotheken voor vensters, audio en invoer.

Dat betekent dat een C++-ontwikkelomgeving niet nodig is om deze bestaande executable te starten. Mogelijk is wel de officiële [Visual C++ Redistributable x64](https://aka.ms/vc14/vc_redist.x64.exe) vereist.

De ontwikkelaar beschrijft diverse frontendvoorzieningen, waaronder stereo-audio, muis- en controllerinput, rewind, undo, invoerreplays en schermschaling. Dat zijn gerapporteerde eigenschappen van dit andere project, geen functionaliteit die in onze fork is overgenomen. De executable is niet uitgevoerd of op veiligheid doorgelicht.

## 3. AW-Recompiled-bronproject

Het tweede archief bevat echte ontwikkelbroncode: 2.510 bestanden, waarvan 2.370 onder `third-party/`. De eerstehands runtime is hoofdzakelijk C/C++20; daarnaast bevat het project een Rust-host. Er is geen eerstehands C#-project aanwezig.

### Twee uitvoeringspaden

| Backend | Beschrijving |
|---|---|
| mGBA | De standaardkeuze in de meegeleverde runtime-CMake-configuratie; gebruikt de mGBA-emulatorcore |
| Recomp | Experimenteel uitvoeringspad met een Rust C-ABI-bridge en vertaalde native code, waarbij niet-vertaalde paden een interpreter-fallback hebben |

Omdat de Windows-release geen externe recomp-host- of game-DLL bevat, is op basis van de bronconfiguratie de standaard mGBA-variant het meest aannemelijk. Dat is een gevolgtrekking, geen runtimeverificatie van de meegeleverde executable.

Een document onder `data/recomp/README.md` rapporteert een vergelijking van framehashes tijdens 600 opstartframes en een langere proef van 20.000 frames in augustus 2026. Daarnaast beschrijft het interactieve tests. Die resultaten worden door de auteur gerapporteerd; ze zijn geen volledige campagnetest. De vermelde native-dekkingscijfers wisselen volgens dat document per test en zijn niet hetzelfde als volledige dekking van het spel. Het meldt ook dat opslag naar savestate-bestanden nog niet geïmplementeerd is voor het experimentele recomp-pad; geheugen-snapshots zijn een afzonderlijke voorziening.

### Wat betekent dit voor ons?

- Een algemene frontend kan los van de uitvoeringsbackend ontworpen worden. Denk aan een eigen interface voor instellingen, invoer en audio.
- Algemene regressie- en validatietests zijn belangrijker dan alleen een succesvolle build of opstartscherm.
- Compileertijd, gebruikersomgeving en runtime-afhankelijkheden zijn afzonderlijke vragen.
- Volgens de meegeleverde README ondersteunt de ontwikkelroute van dit andere project MSVC, Clang of GCC, met CMake 3.25+, Ninja/Visual Studio en Python. Het bewijst niet automatisch dat onze huidige MSVC-buildconfiguratie compatibel is met die alternatieven.
- De Rust-host verwijst naar een afzonderlijke gba-recomp-checkout. De bijbehorende gecompileerde bibliotheek werd niet als eerstehands binair onderdeel in het bronarchief aangetroffen.

### Wat is als algemeen ontwerpidee herbruikbaar?

| Onderzoekspunt | Algemene leerwaarde |
|---|---|
| Afzonderlijke frontend en backend | Houd interface, venster, invoer en instellingen los van de uitvoeringstechniek |
| Neutrale C-ABI tussen componenten | Leg versie, inputs/outputs, eigendom van buffers en foutafhandeling expliciet vast |
| INI-configuratie in de Windows-release | Houd gebruikersinstellingen los van compiler- en buildconfiguratie |
| Gedifferentieerde tests | Test afzonderlijk compiler, linker, invoer, presentatie, tijdsmeting en opslag, in plaats van alleen de lancering |
| Externe runtime- en buildafhankelijkheden | Documenteer de herkomst en versie; een kleine wrapper is niet hetzelfde als een complete runtime |
| Deel van de uitvoering nog via fallback | Vermeld eerlijk welk pad getest wordt en welke beperkingen blijven gelden |

Deze ideeën zijn nuttig voor algemene programma-architectuur en eigen ontwikkelprojecten. Het kopiëren van een game-executable, ROM-specifieke code, configadressen of spelassets is geen algemene oplossing.

Zie [alternatieve compilers](compilers.md). Er is geen game-specifieke code, runtimecode, data of binaire release uit dit archief in deze fork overgenomen.

## 4. Advance Wars 2: Black Hole Rising

`aw2bhr-main.zip` komt inhoudelijk overeen met de documentatie van [Eebit/aw2bhr](https://github.com/Eebit/aw2bhr). De uitvoer van dat project is volgens de Makefile een GBA-ROM van Advance Wars 2 en geen Windows-executable. Het gebruikt een GBA/ARM-toolchain en het bronarchief is grotendeels assembly en onderzoeksdata, met enkele C-bronbestanden.

Dat tweede spel heeft een andere ROM en andere code. Het is dus niet rechtstreeks een uitbreiding van de Advance Wars 1 Windows-runtime. In het aangeleverde archief staat geen afzonderlijk LICENSE-bestand. We nemen de broncode niet over; het project wordt als onderzoeksverwijzing vermeld.

## 5. Conclusie

| Wens | Praktische betekenis |
|---|---|
| Een reeds gecompileerde Windows-app gebruiken zonder C++-compiler | Bestaande prebuilt software kan dit, mits de runtimebibliotheken aanwezig zijn |
| Onze huidige ontwikkelomgeving eenvoudiger maken | Betere prerequisitiecontrole en onafhankelijke proeven met alternatieve C-compilers |
| Uitsluitend C# nodig hebben | Geen rechtstreekse optie voor de aanwezige C/C++-broncode |
| Uitsluitend statische CPU-uitvoering | Het standaard mGBA-pad en interpreter-fallback voldoen niet automatisch aan deze eis |
| Alle gamefuncties als werkend beschouwen | Niet verantwoord zonder volledige afzonderlijke validatie |

De bronnen zijn nuttig voor architectuuronderzoek en algemene ontwikkeltooling. Ze worden niet samengevoegd tot een nieuwe gereconstrueerde game. Het [bronmanifest](bronmanifest.json) documenteert welke archieven lokaal onderzocht zijn.
