# Architectuur op hoofdlijnen

## Wat is statische recompilatie?

Bij statische recompilatie wordt machinecode vooraf vertaald naar code voor een andere uitvoeringomgeving. De vertaler en de gegenereerde code zijn afzonderlijke onderdelen. Consolecode kan afhankelijk zijn van geheugenadressen, timers, interrupts, grafische registers, audio en opslaghardware. Een native programma heeft dan nog altijd een compatibele runtime nodig.

| Begrip | Uitleg |
|---|---|
| Decompilatie | Proberen om begrijpelijke broncode uit een binair programma te reconstrueren |
| Statische recompilatie | Machinecode vooraf vertalen en compileren voor een andere architectuur |
| Runtime | Algemene hardware- en besturingsomgeving waarop vertaalde code kan draaien |
| Interpreter | Machine-instructies tijdens de uitvoering één voor één verwerken |
| JIT-recompiler | Code tijdens de uitvoering vertalen |
| Frontend | Algemene gebruikersinterface, venster, invoer en instellingen |

Een Windows-executable heet dus niet automatisch volledig statisch: de CPU-uitvoering en de runtime moeten afzonderlijk bekeken worden. Hardwarefuncties kunnen nog gemodelleerd worden, en een interpreter-fallback kan aanwezig blijven.

## Bestaande projectstructuur

```mermaid
flowchart TD
    S["Setup en ontwikkelcontroles"] --> T["Algemene recompilatietoolkit"]
    B["Bestaande buildconfiguratie"] --> T
    T --> G["Lokale gegenereerde bestanden"]
    G --> C["Native compiler en runtime"]
    C --> E["Lokale uitvoer"]
```

De originele repository bevat projectconfiguratie en scripts. De algemene toolkit is een externe afhankelijkheid. De huidige hoofdroute gebruikt native C-code en MSVC; de gegenereerde bestanden blijven lokaal. De meer gedetailleerde, oorspronkelijke Engelstalige [architectuurbeschrijving](architecture.md) is ongewijzigd bewaard.

Een belangrijke nuance uit de upstream-architectuur: hoewel vertaalde ROM-code native kan draaien, draait sommige tijdens de uitvoering naar RAM gekopieerde code nog via een interpreter. Claim daarom niet dat elk uitvoeringspad al volledig statisch werkt.

## Waarom de aangeleverde projecten verschillen

- Het oorspronkelijke `sp00nznet/gbarecomp` is een algemene GBA-recompiler met een eigen runtime. Het bovenliggende project is de alpha-integratie die we eerder gebruikten.
- `sergiomanzur/AW-Recompiled` heeft een uitgebreide native desktopfrontend, maar standaard een mGBA-core. Het experimentele recomp-pad gebruikt een Rust-bridge en externe native code, met interpreter-fallback.
- `Eebit/aw2bhr` is een GBA-gerichte decompilatie van een ander spel, geen Windows-runtime.

Detailvergelijking: [vergelijking.md](vergelijking.md).

## Veilige ontwikkelcontroles

De nieuwe controles zijn onafhankelijk van de game:

1. Repo-hygiëne: controleer Git-paden zonder bestanden te verwijderen.
2. Toolchain: controleer versies, compiler, SDK en bibliotheken op Windows.
3. Onafhankelijke compilerproef: C en C++20 compileren, linken en uitvoeren via GCC of Clang.
4. Synthetische tests: tijdelijke ontwikkel-fixtures, geen ROM's of spelassets.

De workflow heeft geen ROM of native game-executable nodig. Een succesvolle controle verifieert de ontwikkelomgeving, niet de volledige gamecompatibiliteit.
