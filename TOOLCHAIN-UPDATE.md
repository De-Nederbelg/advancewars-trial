# Windows toolchain update

This is a local modification of the supplied project's **installation and
developer tooling**, not a new game release. It contains no ROM, generated
game code, executable, or additional game assets. The original translator,
runtime dependency, game-specific configuration, launcher, and QA scripts are
unchanged. The source distribution did not include the contents of its
`ext/gbarecomp` submodule. The upstream alpha compatibility status in README.md
is unchanged: audio and complete game compatibility are not fixed by this
update.

## Getting started

1. Extract the complete archive into a normal folder on Windows.
2. Double-click **Check-Toolchain.cmd**. This checks the installed x64 C/C++
   developer environment; when the prerequisites are present it compiles,
   links, and runs a temporary SDL2 version-check program. It does not read a
   ROM, run a game build, or start a game executable.
3. If the log reports missing components, use **Repair-Toolchain.cmd**. It
   offers installations from the normal Git for Windows, CMake, Microsoft
   vcpkg, and SDL2 package sources, with confirmation. For a missing Visual
   Studio toolset/SDK, install [Visual Studio 2022 Build Tools](https://aka.ms/vs/17/release/vs_buildtools.exe)
   with **Desktop development with C++**, MSVC v143 (x64/x86) and a Windows SDK.
4. Re-run the check. Once ready, the project's original setup entry point
   uses the improved prerequisite check automatically.

The logs are `toolchain-check.log` and `setup.log` in the project folder.
The check's exit code is 0 for ready and nonzero if a check fails.
The optional compile test is not a test of game compatibility.

## What changed

| Original possibility | Improvement |
|---|---|
| VS detection could accept a different major release | Select a real Visual Studio 2022 (17.x) C++ installation |
| A CMake executable was accepted without checking its version | Require CMake 3.21+ for the VS 2022 generator |
| A developer prompt or custom tool PATH could be discarded | Preserve process PATH and examine normal Git/CMake installation paths, including the VS-bundled CMake |
| A vcpkg checkout with no executable could be cloned over | Detect an existing checkout and offer to bootstrap it; never delete or overwrite unrelated folders |
| Only SDL2.dll was checked | Check the x64 runtime, SDL2 headers, import library, and CMake config |
| No independent compiler/linker check | Optional tiny C + SDL2 build and execution using a fresh temp directory; no project/game files used |
| Logs could not be generated without starting the normal setup flow | Run the standalone diagnostic first |

A read-only `Check-Toolchain.cmd` writes a log and optionally creates and
removes a uniquely named temporary test directory. It never installs
packages. Repair only offers to install missing prerequisites; it never
automatically removes an existing package, overwrites unrelated folders, or
changes the permanent system PATH or machine execution policy. The launcher
uses a process-scoped PowerShell execution-policy setting, just like the
original installer.

## Optional parameters

From a normal **Command Prompt**, in the extracted folder:

```bat
Check-Toolchain.cmd -SkipCompile
Check-Toolchain.cmd -VcpkgRoot "D:\Developer Tools\vcpkg"
Repair-Toolchain.cmd -VcpkgRoot "D:\Developer Tools\vcpkg"
Setup.cmd -VcpkgRoot "D:\Developer Tools\vcpkg" -VerifyToolchain
```

* `-SkipCompile` only checks versions and files, not compiler/linker execution.
* `-VcpkgRoot` chooses the vcpkg installation explicitly. Use the same
  path for checking and setup. If not specified, an existing VCPKG_ROOT
  environment setting takes precedence. Otherwise, a suitable existing
  installation is preferred or the user's home folder is selected.
* `-VerifyToolchain` optionally enables the tiny C/SDL2 compiler test inside
  the normal setup prerequisite step. The standalone check enables it by
  default.

A folder containing an incomplete or unrelated vcpkg checkout is not
deleted. Specify a fresh empty directory or fix the existing installation.
For an incomplete SDL2 package, the report lists each missing file. Resolve
a damaged package through vcpkg or use a clean, separate vcpkg directory;
this helper does not automatically uninstall shared dependencies.

## Testing scope

A PowerShell-only test suite for the installer helper is in
`tests\test-toolchain.ps1`. It uses temporary fake development-tool paths,
never ROMs or game code. It does not install anything.

```bat
powershell.exe -NoProfile -ExecutionPolicy Bypass -File tests\test-toolchain.ps1
```

Preparation checks performed:

- The game-specific files and original downstream setup stages were verified
  byte for byte against the supplied ZIP; no game build was run.
- Structural quoting/delimiter checks ran on the PowerShell files. These
  are not a full PowerShell parser or an execution test.
- The generic smoke C program compiled and ran against SDL 2.32.4 on the
  Linux preparation system, using a minimal test-only API declaration
  because the full SDL development headers were not installed there.
- The PowerShell test suite and the MSVC/SDL2 smoke test have not been
  executed on Windows. Run Check-Toolchain.cmd on Windows to verify the
  actual compiler, SDK, vcpkg and SDL2 installation.
- The finished ZIP passed an archive-integrity and contents check.

References:
- https://cmake.org/cmake/help/latest/generator/Visual%20Studio%2017%202022.html
- https://learn.microsoft.com/en-us/vcpkg/users/buildsystems/cmake-integration/
- https://learn.microsoft.com/en-us/cpp/overview/acquire-msvc
