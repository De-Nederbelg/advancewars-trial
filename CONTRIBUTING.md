# Bijdragen aan deze fork

Bedankt om de ontwikkelomgeving en documentatie te verbeteren. Hou wijzigingen klein, reproduceerbaar en duidelijk gescheiden van lokale spelgegevens.

## Onderzoeks- en publicatiebeleid

Publiceer uitsluitend ontwikkeltooling, eigen algemene tests en documentatie/bronverwijzingen waarvoor je de passende rechten hebt. Voeg geen oorspronkelijke ROM, gegenereerde spelcode, game-executable, game-assets, symbolendumps uit een ROM, saves, lokale configuraties met persoonsgegevens of geheime gegevens toe.

Behoud de originele MIT-licentie en upstream-attributie. Andere bronprojecten hebben hun eigen licentievoorwaarden; de links in het bronnenoverzicht zijn verwijzingen en geen overname van hun code of data.

## Controle vóór een commit

Werk verder in de bestaande Git-kloon. Kopieer de nieuwe projectbestanden uit de ZIP naar de projectmap en behoud de aanwezige `.git`-map, bestaande submoduleverwijzing en je eigen lokale wijzigingen.

```powershell
git status --short
git diff --stat
git diff --check
```

Controleer vervolgens welke bestanden je bewust staged. Voer na het toevoegen van de gewenste wijzigingen uit:

```powershell
git diff --cached --stat
git diff --cached --name-only
Check-Repository.cmd
```

In PowerShell gebruik je desgewenst `.\Check-Repository.cmd`. De checker heeft Python 3.10 of nieuwer nodig en geeft een niet-nul exitcode wanneer een gevolgde bestandsnaam onder de uitgesloten categorieën valt.

De controle kijkt uitsluitend naar Git-indexpaden. Ze scant de inhoud van tekstbestanden niet op geheimen, kan onherkenbaar hernoemde data niet detecteren en controleert geen oudere commits. Bekijk daarom ook de staged diff zelf.

Als Visual Studio-cachebestanden al gevolgd worden:

```powershell
git rm -r --cached --ignore-unmatch -- .vs
git status --short
```

Dat verwijdert enkel de registratie in Git, niet de lokale bestanden. Een bestaande Git-geschiedenis met per ongeluk opgenomen gegevens wordt hiermee niet gewist; push in dat geval niet verder voordat je de geschiedenis bewust hebt gecontroleerd.

Een duidelijke commitboodschap voor enkel deze update is bijvoorbeeld `docs en tooling: NL-bronnenbundel en ontwikkelcontroles`.

## Testen van ontwikkeltooling

- `Check-Toolchain.cmd` voor de werkelijke Windows-toolchain.
- [Onafhankelijke C/C++20-proef](examples/native-compiler-check/README.md) voor een alternatieve compiler.
- `python -m unittest discover -s tests -p test_repository_check.py` voor de repo-controle.
- `powershell.exe -NoProfile -File tests\test-toolchain.ps1` voor de synthetische testfixtures van de Windows-helper.

## GitHub Actions

De workflow `Ontwikkelcontroles` gebruikt enkel read-only repo-toegang en een vastgepinde checkout-action. Submodules worden niet opgehaald; er wordt geen gamecode gegenereerd, gecompileerd of uitgevoerd. De workflow bouwt geen release en uploadt geen binaries.

Controleer na je eigen push de resultaten onder het tabblad **Actions**. In een fork kan het nodig zijn de workflow eerst zelf in te schakelen. Een groene check bevestigt alleen de uitgevoerde ontwikkelcontroles, niet de volledige gamecompatibiliteit.

## Documentatie

- Nieuwe algemene documentatie in het Nederlands.
- Gebruik concrete teststatussen: *getest en geslaagd*, *nog niet getest* en *bekend beperkt* zijn verschillende toestanden.
- Behoud originele licenties, upstream-history en technische verwijzingen.
