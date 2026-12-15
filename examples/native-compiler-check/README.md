# Onafhankelijke native compilerproef

Dit kleine eigen voorbeeld controleert of een C11- en C++20-compiler samen een native programma kunnen maken. Het controleert de compiler, C/C++ ABI, linker en uitvoering. De proef gebruikt geen code, data of assets uit een game.

## Uitvoeren

Open een omgeving waarin de gewenste compiler aanwezig is, bijvoorbeeld MSYS2 **UCRT64** voor GCC of **CLANG64** voor Clang. Ga naar de hoofdmap van de repository.

```bash
bash examples/native-compiler-check/check.sh gcc
bash examples/native-compiler-check/check.sh clang
```

Gebruik `--direct` om de compiler rechtstreeks te testen:

```bash
bash examples/native-compiler-check/check.sh gcc --direct
```

Gebruik `--cmake` om CMake en Ninja verplicht mee te testen:

```bash
bash examples/native-compiler-check/check.sh clang --cmake
```

Zonder die optie probeert de proef CMake/Ninja als beide aanwezig zijn, anders een rechtstreekse compilatie. De test gebruikt uitsluitend een uniek tijdelijk pad en verwijdert alleen die eigen tijdelijke map na afloop.

Het proefprogramma telt vier getallen op via een C-functie die door C++20 aangeroepen wordt. Een exitcode 0 bevestigt de geslaagde onafhankelijke compilatie en uitvoering.

**Let op:** de proef is geen alternatieve gamebuild. Het hoofdproject blijft zijn oorspronkelijke MSVC-buildconfiguratie gebruiken. Zie [compilerkeuzes](../../docs/compilers.md).
