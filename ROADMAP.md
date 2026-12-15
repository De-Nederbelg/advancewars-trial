# Roadmap

Deze roadmap maakt onderscheid tussen verbeteringen aan de fork en de compatibiliteit van het oorspronkelijke onderzoek. Ze is geen belofte dat de volledige game opnieuw is geïmplementeerd.

## Gereed in de fork

- [x] Nederlandstalige hoofdhandleiding, documentatie en bronnenoverzicht.
- [x] Visual Studio 2022, CMake, Git, vcpkg en SDL2 beter gecontroleerd.
- [x] Losse toolchain-check en opt-in repair.
- [x] Visual Studio-cache uit Git houden (`.vs/`).
- [x] De drie aangeleverde archieven vergelijken en hun herkomst documenteren.
- [x] Een onafhankelijke C/C++20-proef voor GCC en Clang toevoegen.
- [x] Repositorycontrole tegen onbedoeld tracken van lokale game-/buildbestanden.
- [x] GitHub Actions-workflow voor algemene ontwikkelcontroles toevoegen.

## Volgende stappen voor ontwikkeltooling

- [ ] Eerste Windows-run van de synthetische PowerShell-tests in GitHub Actions controleren.
- [ ] Op Windows de bestaande compiler/linker/SDL2-proef uitvoeren.
- [ ] De onafhankelijke GCC-proef in MSYS2 UCRT64 en Clang-proef in CLANG64 bevestigen.
- [ ] Algemene compilerkeuzes verder vergelijken, met gescheiden buildmappen en passende bibliotheek-ABI's.
- [ ] In rapportage onderscheid blijven maken tussen een geslaagde compileertest en daadwerkelijk getest gedrag.

## Openstaande upstream-status

Volgens de oorspronkelijke [roadmap](docs/roadmap-upstream.en.md) zijn onder meer de volgende onderdelen nog niet volledig afgerond of bewezen:

- Geluidsuitvoer en runtime-ondersteuning voor code die vanuit RAM wordt uitgevoerd.
- Sommige grafische effecten, waaronder mosaic.
- Volledige campagnecompatibiliteit en langere regressietests.
- Frame-timing en volledige juistheid bij verschillende uitvoeringspaden.

De nieuwe documentatie en tests corrigeren deze punten niet; ze maken de technische beperkingen zichtbaar. De andere aangeleverde projecten hebben verschillende backends en eigen beperkingen en zijn geen rechtstreekse vervanging.

## Buiten scope van deze uitgave

- De game opnieuw reconstrueren of spelassets uit andere projecten overnemen.
- ROM's, originele gamegegevens, gegenereerde spelcode, builds of saves verspreiden.
- Een C#-backend aan de bestaande statische recompilator toevoegen zonder een onafhankelijk ontwerp en validatie.
- Een volledige gamecompatibiliteit claimen op basis van een installer- of compilatietest.

Bronnen en afwegingen: [projectvergelijking](docs/vergelijking.md), [architectuur](docs/architectuur-nl.md) en [validatie](docs/validatie.md).
