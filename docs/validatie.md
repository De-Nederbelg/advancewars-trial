# Validatie en testresultaten

Deze update test de **algemene ontwikkelomgeving**, niet het spel. De bestaande game-build, ROM-vertaling, gameplaytests, audio en campagnegedrag zijn niet uitgevoerd tijdens de voorbereiding.

## Resultaten tijdens de voorbereiding

| Controle | Status | Wat precies is vastgesteld |
|---|---|---|
| Herkomst van de drie archieven | Geslaagd | Bestandslijst, README/configuratie, SHA-256 en rol van de archieven gecontroleerd |
| Bestaande Windows-release analyseren | Geslaagd (statisch) | PE x86-64 en directe DLL-imports geïnspecteerd; executable niet gestart |
| Python repositorycontrole | Geslaagd | 8 unit-/integratietests met synthetische bestandspaden en tijdelijke Git-repositories, Python 3.12 |
| Git-cache-regressie | Geslaagd | Een synthetisch Visual Studio-cachebestand werd genegeerd en een geforceerd toegevoegd uitgesloten bestand gedetecteerd |
| Algemene GCC-proef, `--direct` | Geslaagd | C11, C++20, linker en uitvoering met GCC/G++ 14.2 op Linux |
| Algemene GCC-proef, automatische modus | Geslaagd | Directe modus gekozen omdat CMake/Ninja niet beschikbaar waren |
| Bash-script | Geslaagd (syntax) | `bash -n` |
| GitHub Actions-workflow | Geslaagd (structureel) | YAML ingelezen; jobs en beperkingen op toegangsrechten gecontroleerd |
| Volledige ZIP en bronbehoud | Geslaagd (pakketcontrole) | Inhoud en ZIP-integriteit gecontroleerd; originele spelgerelateerde bestanden onveranderd |
| Clang-proef | Nog niet lokaal getest | Clang was niet aanwezig in de voorbereidingsomgeving |
| CMake/Ninja-pad | Nog niet lokaal getest | CMake/Ninja waren niet aanwezig in de voorbereidingsomgeving |
| PowerShell/Windows-ontwikkeltools | Nog niet uitgevoerd op Windows | PowerShell en Windows MSVC zijn niet beschikbaar op de Linux-machine |
| GitHub Actions-uitvoering | Nog niet uitgevoerd door deze update | Zichtbaar nadat de gebruiker de workflow in de eigen repository pusht en deze mag draaien |
| Gamecompatibiliteit | Niet opnieuw getest | Alle bestaande upstream-beperkingen blijven van toepassing |

De voorgaande toolchain-update bevatte ook een onafhankelijke C/SDL2-voorbeeldproef. Die is toen uitgevoerd op Linux met de aanwezige SDL2-bibliotheek en een minimale testheader voor die specifieke API; dat is geen bewijs voor MSVC/Windows-compatibiliteit.

## De tests zelf uitvoeren

In een bestaande Git-kloon:

```powershell
python -m unittest discover -s tests -p test_repository_check.py -v
python tools/check_repository.py
```

Op Windows:

```powershell
powershell.exe -NoProfile -File tests\test-toolchain.ps1
.\Check-Toolchain.cmd
```

In een MSYS2- of Linux-shell met de bijbehorende compiler:

```bash
bash examples/native-compiler-check/check.sh gcc --direct
bash examples/native-compiler-check/check.sh clang --direct
bash examples/native-compiler-check/check.sh gcc --cmake
```

Voeg alleen compilers toe die je daadwerkelijk wilt testen. Met `--cmake` moeten CMake, Ninja en CTest aanwezig zijn.

## GitHub Actions

De workflow `Ontwikkelcontroles` loopt bij een push naar main, pull request of handmatige start wanneer Actions in de repository beschikbaar zijn. De checkout-action is vastgepind aan de commit van [v7.0.1](https://github.com/actions/checkout/commit/3d3c42e5aac5ba805825da76410c181273ba90b1). GitHub-tokenrechten zijn beperkt tot `contents: read` en checkout bewaart credentials niet.

1. De Ubuntu-job controleert de Git-index en de synthetische tests en compileert een eigen klein C/C++20-programma. Clang en CMake/Ninja worden aanvullend getest wanneer die tools aanwezig zijn.
2. De Windows-job gebruikt de PowerShell-parser en voert alleen de synthetische toolchain-helpertests uit. Die tests gebruiken tijdelijke nepbestanden om installatietoestanden te simuleren.

Er wordt geen pakket of game gemaakt, geen submodule opgehaald, geen upload gedaan en geen aanvullende secrets gebruikt; checkout gebruikt alleen de beperkte, reguliere repositorytoegang. Een game-specifieke runtime of test-ROM is niet nodig.

## Lees de resultaten juist

- **PASS** betekent dat de aangegeven controle geslaagd is.
- **SKIP** betekent dat een optionele compiler of tool niet aanwezig was.
- **FAIL** betekent dat je het betreffende testlog moet bekijken.

Een groene ontwikkelworkflow zegt niets over geluid, volledige campaign, save-statecompatibiliteit of andere gameplay-eigenschappen. Voor die onderdelen blijft de oorspronkelijke gedocumenteerde onderzoeksstatus gelden.
