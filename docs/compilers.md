# Alternatieve compilers en afhankelijkheden

## C++ installeren of C# gebruiken?

Het huidige CMake-project en de algemene recompiler zijn gebaseerd op native C-code en C/C++-ontwikkeltools. MSVC is zowel een C- als C++-compiler; de workload heet in de Visual Studio Installer **Desktop development with C++**.

C# compileert naar .NET-code, niet rechtstreeks naar de gegenereerde C-bestanden. Een eigen algemene C#-frontend zou eventueel een native bibliotheek kunnen aanroepen, maar de native bibliotheek moet nog steeds ergens gecompileerd worden. Een geheel nieuwe managed backend is een afzonderlijk architectuurproject.

Zelfs .NET Native AOT op Windows gebruikt volgens Microsoft een native ontwikkeltoolchain. C# kiezen is dus geen eenvoudige fallback voor ontbrekende MSVC-tools.

Bronnen: [Managed execution process](https://learn.microsoft.com/en-us/dotnet/standard/managed-execution-process), [.NET Native AOT-prerequisites](https://learn.microsoft.com/en-us/dotnet/core/deploying/native-aot/).

## Praktische opties

| Toolchain | Vereist volledige Visual Studio-IDE? | Status voor deze fork |
|---|---|---|
| VS 2022 Build Tools / MSVC v143 | Nee | Originele hoofdroute |
| GCC via MSYS2 UCRT64 | Nee | Onafhankelijke compilerproef voorzien; hoofdbuild niet gevalideerd |
| Clang via MSYS2 CLANG64 | Nee | Onafhankelijke compilerproef voorzien; hoofdbuild niet gevalideerd |
| clang-cl | IDE niet noodzakelijk, maar vaak wel MSVC-headers/SDK/linkomgeving | Niet als hoofdroute geconfigureerd |
| .NET SDK / C# | Nee voor gewone .NET-code | Geen compiler voor de bestaande C/C++-bronbestanden |

Kies voor een algemene native compilerproef bij voorkeur MSYS2 UCRT64 (GCC), of CLANG64 als je LLVM wilt proberen. Gebruik per toolchain afzonderlijke buildmappen en bijpassende bibliotheken. Een willekeurige MSVC-importbibliotheek of C++-objectbestand is niet vanzelf compatibel met GCC/Clang voor een andere ABI.

## GCC met MSYS2 UCRT64

Installeer [MSYS2](https://www.msys2.org/) via de officiële distributie, open de **UCRT64**-shell en volg de [pakketbeheerhandleiding](https://www.msys2.org/docs/package-management/). Voor een zelfstandig algemeen ontwikkelvoorbeeld zijn deze pakketten relevant:

```bash
pacman -S mingw-w64-ucrt-x86_64-gcc mingw-w64-ucrt-x86_64-cmake mingw-w64-ucrt-x86_64-ninja
```

Ga in die shell naar je projectmap en voer uitsluitend de onafhankelijke [compilerproef](../examples/native-compiler-check/README.md) uit:

```bash
bash examples/native-compiler-check/check.sh gcc
```

De proef compileert een klein eigen C-bestand en een C++20-bestand, linkt ze en voert het resultaat uit. Er is geen ROM of game-afhankelijkheid nodig. Als CMake/Ninja niet beschikbaar zijn, kan ze rechtstreeks via gcc/g++ uitgevoerd worden.

## Clang met MSYS2 CLANG64

Open de **CLANG64**-shell, selecteer de passende pakketten en voer de algemene proef uit:

```bash
pacman -S mingw-w64-clang-x86_64-clang mingw-w64-clang-x86_64-cmake mingw-w64-clang-x86_64-ninja
bash examples/native-compiler-check/check.sh clang
```

Installeer deze pakketten niet door de UCRT64- en CLANG64-omgevingen te vermengen. Als je al passende compilers geïnstalleerd hebt, is een nieuwe installatie niet nodig.

Links: [MSYS2-omgevingen](https://www.msys2.org/docs/environments/), [CMake in MSYS2](https://www.msys2.org/docs/cmake/), [Ninja](https://ninja-build.org/), [LLVM](https://llvm.org/).

## Wat deze update niet doet

De bestaande hoofd-build gebruikt nog de Visual Studio 17 2022-generator. De aparte compilerproef is bewust geen fallback die het oorspronkelijke spel compileert. Voor algemeen eigen programmeerwerk is het een betrouwbare start om te controleren of je alternatief een native C/C++20-programma kan bouwen.

Voer geen conclusies over gamecompatibiliteit af uit deze proef. Een geslaagde toolchain-test bewijst alleen dat de geteste computer een klein native programma kan compileren en uitvoeren.

## Reeds gecompileerde Windows-programma's

Een compiler is niet noodzakelijk op de computer waarop een bestaande native applicatie alleen uitgevoerd wordt. Tijdens inspectie van de aangeleverde AW-Recompiled-release werden imports uit de Microsoft C++-runtime aangetroffen. De officiële [Visual C++ Redistributable](https://learn.microsoft.com/en-us/cpp/windows/latest-supported-vc-redist/) levert die algemene runtimebibliotheken wanneer ze ontbreken. De executable zelf is niet in deze repository opgenomen en is tijdens inspectie niet gestart.
