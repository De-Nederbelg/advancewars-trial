# Advance Wars Trial

[![Ontwikkelcontroles](https://github.com/De-Nederbelg/advancewars-trial/actions/workflows/developer-checks.yml/badge.svg)](https://github.com/De-Nederbelg/advancewars-trial/actions/workflows/developer-checks.yml)

**Nederlandstalige ontwikkel- en onderzoeksfork van [sp00nznet/advancewars](https://github.com/sp00nznet/advancewars).**

Het oorspronkelijke project onderzoekt statische recompilatie van GBA-code naar native Windows-code. Deze fork bundelt betere installatiecontroles, Nederlandstalige documentatie, een vergelijking met andere recompilatieprojecten en spelonafhankelijke ontwikkeltests.

[English reference README](README.en.md) · [Nederlandse handleiding](docs/handleiding.md) · [Roadmap](ROADMAP.md) · [Bronnen](docs/bronnen.md)

> **Status: alpha.** Dit is een update van de documentatie en ontwikkeltooling, geen nieuwe volledig speelbare release. De spelcompatibiliteit van het oorspronkelijke project is niet gewijzigd of opnieuw gevalideerd.

## Aan de slag op Windows

1. Pak het project uit of gebruik je bestaande Git-kloon.
2. Voer **`Check-Toolchain.cmd`** uit. Dit controleert de compiler, CMake en SDL2 met een klein onafhankelijk testprogramma.
3. Gebruik bij ontbrekende onderdelen eventueel **`Repair-Toolchain.cmd`**. Installaties worden afzonderlijk ter bevestiging aangeboden.
4. Het bestaande **`Setup.cmd`** behoudt zijn oorspronkelijke werking nadat de vereiste ontwikkeltools gecontroleerd zijn.

De actuele hoofdroute gebruikt Visual Studio **2022** Build Tools met de C++-workload, CMake **3.21 of nieuwer**, Git en de SDL2-ontwikkelbibliotheek via vcpkg. De volledige Visual Studio-IDE is niet noodzakelijk.

Een aparte [compilerproef](examples/native-compiler-check/README.md) kan GCC of Clang testen zonder de game te bouwen. Daarmee wordt **nog niet** aangetoond dat de hoofdrecompiler met die compiler werkt. Zie [alternatieve compilers](docs/compilers.md) voor de mogelijkheden en beperkingen.

## Onderzoeksstatus

De onderstaande status is gebaseerd op de meegeleverde upstream-documentatie, niet op een nieuwe uitvoering van het spel.

| Onderdeel | Status van het oorspronkelijke project |
|---|---|
| Native compilatie van ROM-code | Gerapporteerd werkend in de geteste situaties |
| Opstarten, intro en menu's | Gerapporteerd werkend |
| Trainingsmissies | Eerste twee gerapporteerd getest tot het einde |
| Opslaan en laden | Basisfunctionaliteit gerapporteerd werkend |
| Geluidsuitvoer | Nog niet geïmplementeerd volgens upstream |
| Volledige campagne | Niet volledig gevalideerd |
| Volledig statische uitvoering zonder interpreter-fallback | Niet aangetoond voor alle uitgevoerde code |

Zie [architectuur op hoofdlijnen](docs/architectuur-nl.md) en [vergelijking van projecten](docs/vergelijking.md). Algemene frontendfuncties van AW-Recompiled, zoals audio, rewind en invoer, betekenen niet automatisch dat hetzelfde in deze fork al werkt.

## Documentatie

| Document | Inhoud |
|---|---|
| [Handleiding](docs/handleiding.md) | Windows, installatie, logs en veelvoorkomende fouten |
| [Toolchain-update](TOOLCHAIN-UPDATE.md) | Veranderingen in de installatiecontroles |
| [Architectuur](docs/architectuur-nl.md) | Statische recompilatie, runtime en interpreter-fallback |
| [Projectvergelijking](docs/vergelijking.md) | De drie aangeleverde archieven en hun technische betekenis |
| [Alternatieve compilers](docs/compilers.md) | GCC, Clang, Ninja en de rol van C# |
| [Bronnen en herkomst](docs/bronnen.md) | Projecten, officiële documentatie en archiefmanifest |
| [Roadmap](ROADMAP.md) | Afgewerkte en openstaande onderdelen |
| [Validatie](docs/validatie.md) | Wat werkelijk getest is en wat nog niet |
| [Bijdragen](CONTRIBUTING.md) | Veilige Git-workflow en publicatiecontroles |
| [Changelog](CHANGELOG.md) | Lokale wijzigingen en upstream-geschiedenis |

De originele Engelstalige README, architectuur en roadmap blijven beschikbaar als referentie. Bestandsnamen, code-identifiers, foutmeldingen en de oorspronkelijke licentietekst zijn niet onnodig vertaald.

## Voor je wijzigingen naar GitHub pusht

Voer **`Check-Repository.cmd`** uit in je bestaande Git-kloon (vereist Python 3.10+). Deze controle kijkt uitsluitend naar de paden in de Git-index en meldt onder andere ROM's, gegenereerde broncode, binaries, saves en Visual Studio-caches. Ze verandert geen bestanden en verwijdert niets.

De workflow **Ontwikkelcontroles** voert op GitHub dezelfde repositorycontrole uit, naast kleine synthetische PowerShell- en C/C++-tests. Er wordt geen ROM geladen, geen game gebouwd of uitgevoerd en geen uitvoerbaar spel gepubliceerd.

**Publiceer geen persoonlijke ROM, gegenereerde spelcode, game-executable of game-assets.** Controleer altijd je Git-status en staged diff. Zie [CONTRIBUTING.md](CONTRIBUTING.md).

## Herkomst en licentie

- Oorspronkelijk project: [sp00nznet/advancewars](https://github.com/sp00nznet/advancewars).
- Algemene recompilatietoolkit: [sp00nznet/gbarecomp](https://github.com/sp00nznet/gbarecomp).
- Aanvullende onderzoeksbronnen: [AW-Recompiled](https://github.com/sergiomanzur/AW-Recompiled), [JRickey/gba-recomp](https://github.com/JRickey/gba-recomp) en [Eebit/aw2bhr](https://github.com/Eebit/aw2bhr). Zie het [bronnenoverzicht](docs/bronnen.md) voor het onderscheid tussen deze projecten.

De bestaande [MIT-licentie](LICENSE) en upstream-vermeldingen zijn behouden. De licentie van een ontwikkeltool is niet hetzelfde als toestemming om oorspronkelijke spelinhoud te verspreiden. Dit is een onafhankelijke onderzoeksfork en geen officiële release van Nintendo of Intelligent Systems.
