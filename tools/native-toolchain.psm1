# Generic Windows x64 CMake / Visual Studio 2022 / SDL2 prerequisite checks.
# Compatible with Windows PowerShell 5.1. No ROMs, game code or game executables
# are read, generated, compiled, or launched by this module.
# SPDX-License-Identifier: MIT

$script:NtLogFile = $null

function Write-NtLog {
    param([string]$Message, [string]$Color = 'Gray', [switch]$Quiet)
    if (-not $Quiet) { Write-Host $Message -ForegroundColor $Color }
    if ($script:NtLogFile) {
        try {
            Add-Content -LiteralPath $script:NtLogFile -Value $Message -Encoding UTF8 -ErrorAction Stop
        } catch {
            Write-Warning ("Could not write toolchain log: " + $_.Exception.Message)
        }
    }
}

function Join-NtPath {
    param([string[]]$Parts)
    $seen = @{}
    $items = @(
        foreach ($part in $Parts) {
            if ([string]::IsNullOrWhiteSpace($part)) { continue }
            foreach ($entry in ($part -split ';')) {
                $entry = ([string]$entry).Trim()
                if ($entry -and -not $seen.ContainsKey($entry)) {
                    $seen[$entry] = $true
                    $entry
                }
            }
        }
    )
    return ($items -join ';')
}

function Update-NtPath {
    # Do not throw away PATH entries that the caller or a developer prompt added.
    $env:Path = Join-NtPath -Parts @(
        $env:Path,
        [Environment]::GetEnvironmentVariable('Path', 'Machine'),
        [Environment]::GetEnvironmentVariable('Path', 'User')
    )
}

function Add-NtPathFirst {
    param([string]$Directory)
    if ($Directory) { $env:Path = Join-NtPath -Parts @($Directory, $env:Path) }
}

function Get-NtApplication {
    param([string]$Name)
    $command = Get-Command -Name $Name -CommandType Application -ErrorAction SilentlyContinue |
        Select-Object -First 1
    if ($command) { return $command.Path }
}

function Get-NtCMakeVersion {
    param([string]$Text)
    if ($Text -match '(?im)^\s*cmake version\s+(\d+\.\d+(?:\.\d+){0,2})') {
        try { return [version]$Matches[1] } catch { return $null }
    }
    return $null
}

function Invoke-NtProcess {
    param(
        [Parameter(Mandatory = $true)][string]$File,
        [string[]]$Arguments = @(),
        [switch]$Quiet
    )
    Write-NtLog ("  > " + $File + " " + ($Arguments -join ' ')) -Quiet:$Quiet
    $old = $ErrorActionPreference
    $lines = @()
    $code = 1
    if (-not (Test-Path -LiteralPath $File -PathType Leaf)) {
        Write-NtLog "  Executable is missing: $File" 'Red' -Quiet:$Quiet
        return [pscustomobject]@{ ExitCode = 1; Text = "Executable is missing: $File" }
    }
    try {
        $ErrorActionPreference = 'Continue'
        # Avoid cmd /c string construction: the call operator keeps arguments
        # separate, including executable and project paths containing spaces.
        $lines = @(
            & $File @Arguments 2>&1 | ForEach-Object {
                $line = [string]$_
                Write-NtLog $line -Quiet:$Quiet
                $line
            }
        )
        $code = $LASTEXITCODE
        if ($null -eq $code) { $code = 1 }
    } catch {
        $lines += $_.Exception.Message
        Write-NtLog $_.Exception.Message 'Red'
        $code = 1
    } finally {
        $ErrorActionPreference = $old
    }
    Write-NtLog "  Exit code: $code" -Quiet:$Quiet
    return [pscustomobject]@{ ExitCode = [int]$code; Text = ($lines -join "`n") }
}

function Confirm-NtInstall {
    param([string]$Question)
    $answer = Read-Host "$Question [y/N]"
    return ($answer -match '^(y|yes|j|ja)$')
}

function Find-NtVisualStudio {
    $roots = @(${env:ProgramFiles(x86)}, $env:ProgramFiles) | Where-Object { $_ }
    $candidates = @(Get-NtApplication 'vswhere.exe')
    foreach ($root in $roots) {
        $candidates += Join-Path $root 'Microsoft Visual Studio\Installer\vswhere.exe'
    }
    foreach ($where in ($candidates | Where-Object { $_ } | Select-Object -Unique)) {
        if (-not (Test-Path -LiteralPath $where -PathType Leaf)) { continue }
        # Only VS 17.x: a newer Visual Studio major version is not the VS 2022 generator.
        $result = Invoke-NtProcess -File $where -Arguments @(
            '-latest', '-products', '*', '-version', '[17.0,18.0)',
            '-requires', 'Microsoft.VisualStudio.Component.VC.Tools.x86.x64',
            '-property', 'installationPath'
        ) -Quiet
        if ($result.ExitCode -ne 0) { continue }
        foreach ($line in ($result.Text -split '\r?\n' | ForEach-Object { $_.Trim() })) {
            if ($line -and (Test-Path -LiteralPath $line -PathType Container) -and
                (Test-Path -LiteralPath (Join-Path $line 'VC\Auxiliary\Build\vcvars64.bat') -PathType Leaf)) {
                return $line
            }
        }
    }
    return $null
}

function Find-NtGit {
    $candidates = @(Get-NtApplication 'git.exe')
    foreach ($root in (@($env:ProgramFiles, ${env:ProgramFiles(x86)}) | Where-Object { $_ })) {
        $candidates += Join-Path $root 'Git\cmd\git.exe'
    }
    if ($env:LOCALAPPDATA) { $candidates += Join-Path $env:LOCALAPPDATA 'Programs\Git\cmd\git.exe' }
    foreach ($path in ($candidates | Where-Object { $_ } | Select-Object -Unique)) {
        if (-not (Test-Path -LiteralPath $path -PathType Leaf)) { continue }
        $result = Invoke-NtProcess -File $path -Arguments @('--version') -Quiet
        if ($result.ExitCode -eq 0 -and $result.Text -match '(?i)git version') {
            return [pscustomobject]@{ Path = $path; Version = $result.Text.Trim() }
        }
    }
    return $null
}

function Find-NtCMake {
    param([string]$VisualStudio)
    $candidates = @(Get-NtApplication 'cmake.exe')
    foreach ($root in (@($env:ProgramFiles, ${env:ProgramFiles(x86)}) | Where-Object { $_ })) {
        $candidates += Join-Path $root 'CMake\bin\cmake.exe'
    }
    if ($env:LOCALAPPDATA) { $candidates += Join-Path $env:LOCALAPPDATA 'Programs\CMake\bin\cmake.exe' }
    if ($VisualStudio) {
        $candidates += Join-Path $VisualStudio 'Common7\IDE\CommonExtensions\Microsoft\CMake\CMake\bin\cmake.exe'
    }
    foreach ($path in ($candidates | Where-Object { $_ } | Select-Object -Unique)) {
        if (-not (Test-Path -LiteralPath $path -PathType Leaf)) { continue }
        $result = Invoke-NtProcess -File $path -Arguments @('--version') -Quiet
        $version = Get-NtCMakeVersion -Text $result.Text
        if ($result.ExitCode -eq 0 -and $version -and $version -ge [version]'3.21') {
            return [pscustomobject]@{ Path = $path; Version = $version }
        }
        if ($version) {
            Write-NtLog "  Ignoring CMake $version at $path (VS 2022 generator requires 3.21+)." 'Yellow'
        }
    }
    return $null
}

function Install-NtWingetPackage {
    param([string]$Id, [string]$Label)
    $winget = Get-NtApplication 'winget.exe'
    if (-not $winget) {
        Write-NtLog "  Windows Package Manager (winget) is unavailable; install $Label manually." 'Yellow'
        return
    }
    if (-not (Confirm-NtInstall "  Install or update $Label through winget now?")) { return }
    # No automatic acceptance of package agreements or source terms.
    # winget shows its own prompts; any failure is retained in the log.
    $null = Invoke-NtProcess -File $winget -Arguments @('install', '--exact', '--id', $Id, '--source', 'winget')
    Update-NtPath
}

function Get-NtVcpkgState {
    param([Parameter(Mandatory = $true)][string]$Root)
    if (-not (Test-Path -LiteralPath $Root)) { return 'Empty' }
    if (-not (Test-Path -LiteralPath $Root -PathType Container)) { return 'Invalid' }

    $toolchain = Join-Path $Root 'scripts\buildsystems\vcpkg.cmake'
    $bootstrap = Join-Path $Root 'bootstrap-vcpkg.bat'
    $exe = Join-Path $Root 'vcpkg.exe'
    if (Test-Path -LiteralPath $toolchain -PathType Leaf) {
        if (Test-Path -LiteralPath $exe -PathType Leaf) { return 'Ready' }
        if (Test-Path -LiteralPath $bootstrap -PathType Leaf) { return 'NeedsBootstrap' }
    }
    try {
        if (@(Get-ChildItem -LiteralPath $Root -Force -ErrorAction Stop).Count -eq 0) { return 'Empty' }
    } catch { return 'Invalid' }
    return 'Invalid'
}

function Get-NtFullPath {
    param([Parameter(Mandatory = $true)][string]$Path)
    $clean = [Environment]::ExpandEnvironmentVariables($Path.Trim().Trim('"'))
    if (-not $clean) { throw 'The selected path is empty.' }
    return [IO.Path]::GetFullPath($clean)
}

function Resolve-NtVcpkgRoot {
    param([string]$Requested)
    # An explicit path or an already configured VCPKG_ROOT wins. Never delete
    # unrelated files or switch a user's configured installation silently.
    if ($Requested) { return (Get-NtFullPath $Requested) }
    if ($env:VCPKG_ROOT) { return (Get-NtFullPath $env:VCPKG_ROOT) }
    $user = Join-Path $env:USERPROFILE 'vcpkg'
    $candidates = @('C:\vcpkg', $user)
    foreach ($state in @('Ready', 'NeedsBootstrap')) {
        foreach ($candidate in $candidates) {
            if ((Get-NtVcpkgState -Root $candidate) -eq $state) { return $candidate }
        }
    }
    # Prefer a user-writable location for a new checkout.
    return $user
}

function Get-NtMissingSdl2Files {
    param([Parameter(Mandatory = $true)][string]$Root)
    $installed = Join-Path $Root 'installed\x64-windows'
    foreach ($relative in @('bin\SDL2.dll', 'lib\SDL2.lib', 'include\SDL2\SDL.h')) {
        if (-not (Test-Path -LiteralPath (Join-Path $installed $relative) -PathType Leaf)) {
            $relative
        }
    }
    $configA = Join-Path $installed 'share\sdl2\SDL2Config.cmake'
    $configB = Join-Path $installed 'share\sdl2\sdl2-config.cmake'
    if (-not ((Test-Path -LiteralPath $configA -PathType Leaf) -or
              (Test-Path -LiteralPath $configB -PathType Leaf))) {
        'share\sdl2\SDL2Config.cmake (or sdl2-config.cmake)'
    }
}

function Repair-NtVcpkg {
    param([string]$Root, [string]$Git)
    $state = Get-NtVcpkgState -Root $Root
    if ($state -eq 'Empty') {
        if (-not (Confirm-NtInstall "  Clone Microsoft vcpkg into '$Root'?")) { return }
        $parent = Split-Path -Parent $Root
        if (-not (Test-Path -LiteralPath $parent -PathType Container)) {
            New-Item -Path $parent -ItemType Directory -Force | Out-Null
        }
        $result = Invoke-NtProcess -File $Git -Arguments @('clone', '--depth', '1', 'https://github.com/microsoft/vcpkg', $Root)
        if ($result.ExitCode -ne 0) { return }
        $state = Get-NtVcpkgState -Root $Root
    }
    if ($state -eq 'NeedsBootstrap') {
        if (-not (Confirm-NtInstall "  Bootstrap the existing vcpkg checkout at '$Root'?")) { return }
        Push-Location -LiteralPath $Root
        try {
            $null = Invoke-NtProcess -File (Join-Path $Root 'bootstrap-vcpkg.bat') -Arguments @('-disableMetrics')
        } finally { Pop-Location }
        # Validate the actual result; do not trust merely finding a directory.
    }
}

function Install-NtSdl2 {
    param([string]$Root)
    if (-not (Confirm-NtInstall "  Install the x64-windows SDL2 development package through vcpkg?")) { return }
    Push-Location -LiteralPath $Root
    try {
        $null = Invoke-NtProcess -File (Join-Path $Root 'vcpkg.exe') -Arguments @('install', 'sdl2:x64-windows')
    } finally { Pop-Location }
}

function Test-NtNativeToolchain {
    param([string]$CMake, [string]$VisualStudio, [string]$VcpkgRoot)
    $scratch = Join-Path ([IO.Path]::GetTempPath()) ('native-toolchain-smoke-' + [guid]::NewGuid().ToString('N'))
    $oldPath = $env:Path
    $created = $false
    try {
        New-Item -Path $scratch -ItemType Directory -ErrorAction Stop | Out-Null
        $created = $true
        $cmakeText = @'
cmake_minimum_required(VERSION 3.21)
project(native_toolchain_smoke C)
find_package(SDL2 CONFIG REQUIRED)
add_executable(toolchain-smoke smoke.c)
target_link_libraries(toolchain-smoke PRIVATE SDL2::SDL2)
'@
        $cText = @'
#define SDL_MAIN_HANDLED
#include <SDL.h>
#include <stdio.h>

int main(void) {
    SDL_version version;
    SDL_GetVersion(&version);
    printf("Native C + SDL2 smoke test: SDL %d.%d.%d\n",
           (int)version.major, (int)version.minor, (int)version.patch);
    return version.major == 2 ? 0 : 1;
}
'@
        Set-Content -LiteralPath (Join-Path $scratch 'CMakeLists.txt') -Encoding ASCII -Value $cmakeText
        Set-Content -LiteralPath (Join-Path $scratch 'smoke.c') -Encoding ASCII -Value $cText
        $build = Join-Path $scratch 'build'
        $vcpkgFile = Join-Path $VcpkgRoot 'scripts\buildsystems\vcpkg.cmake'
        $configured = Invoke-NtProcess -File $CMake -Arguments @(
            '-S', $scratch, '-B', $build, '-G', 'Visual Studio 17 2022', '-A', 'x64',
            "-DCMAKE_GENERATOR_INSTANCE=$VisualStudio",
            "-DCMAKE_TOOLCHAIN_FILE=$vcpkgFile",
            '-DVCPKG_TARGET_TRIPLET=x64-windows', '-DVCPKG_MANIFEST_MODE=OFF'
        )
        if ($configured.ExitCode -ne 0) { return $false }
        $compiled = Invoke-NtProcess -File $CMake -Arguments @('--build', $build, '--config', 'Release')
        if ($compiled.ExitCode -ne 0) { return $false }
        Add-NtPathFirst (Join-Path $VcpkgRoot 'installed\x64-windows\bin')
        $exe = Join-Path $build 'Release\toolchain-smoke.exe'
        if (-not (Test-Path -LiteralPath $exe -PathType Leaf)) { return $false }
        $result = Invoke-NtProcess -File $exe
        return ($result.ExitCode -eq 0 -and $result.Text -match 'Native C \+ SDL2 smoke test: SDL 2\.')
    } catch {
        Write-NtLog ("  Smoke test failed: " + $_.Exception.Message) 'Red'
        return $false
    } finally {
        $env:Path = $oldPath
        if ($created) {
            # Only remove the unique temporary directory made by this function.
            Remove-Item -LiteralPath $scratch -Recurse -Force -ErrorAction SilentlyContinue
        }
    }
}

function Invoke-NativeToolchain {
    [CmdletBinding()]
    param(
        [ValidateSet('Check', 'Install')][string]$Mode = 'Check',
        [string]$VcpkgRoot = '',
        [string]$LogPath = '',
        [switch]$SmokeTest
    )
    $script:NtLogFile = $LogPath
    Write-NtLog "==== Native Windows C/SDL2 toolchain $Mode ($(Get-Date -Format s))" 'Cyan'
    $issues = New-Object 'System.Collections.Generic.List[string]'
    if ($env:OS -ne 'Windows_NT') {
        $issues.Add('This toolchain requires an x64 Windows installation.')
        Write-NtLog $issues[0] 'Red'
        return [pscustomobject]@{ Ready = $false; Issues = @($issues.ToArray()) }
    }
    if (-not [Environment]::Is64BitOperatingSystem) {
        $issues.Add('64-bit Windows is required for this x64 toolchain.')
        Write-NtLog $issues[0] 'Red'
        return [pscustomobject]@{ Ready = $false; Issues = @($issues.ToArray()) }
    }
    Update-NtPath

    # VS 2022 / v143 is intentionally installed by the user through VS Installer.
    $vs = Find-NtVisualStudio
    if ($vs) { Write-NtLog "  [OK] Visual Studio 2022 with C++: $vs" 'Green' }
    else {
        $issues.Add('Visual Studio 2022 Build Tools with Desktop development with C++ (MSVC v143 and Windows SDK).')
        Write-NtLog '  [MISSING] Visual Studio 2022 C++ / v143. Install from https://aka.ms/vs/17/release/vs_buildtools.exe' 'Yellow'
    }

    $git = Find-NtGit
    if (-not $git -and $Mode -eq 'Install') {
        Install-NtWingetPackage -Id 'Git.Git' -Label 'Git for Windows'
        $git = Find-NtGit
    }
    if ($git) {
        Add-NtPathFirst (Split-Path -Parent $git.Path)
        Write-NtLog "  [OK] $($git.Version) at $($git.Path)" 'Green'
    } else {
        $issues.Add('Git for Windows.')
        Write-NtLog '  [MISSING] Git: https://git-scm.com/download/win' 'Yellow'
    }

    $cmake = Find-NtCMake -VisualStudio $vs
    if (-not $cmake -and $Mode -eq 'Install') {
        Install-NtWingetPackage -Id 'Kitware.CMake' -Label 'CMake'
        $cmake = Find-NtCMake -VisualStudio $vs
    }
    if ($cmake) {
        Add-NtPathFirst (Split-Path -Parent $cmake.Path)
        Write-NtLog "  [OK] CMake $($cmake.Version) at $($cmake.Path)" 'Green'
    } else {
        $issues.Add('CMake 3.21 or newer (VS 2022 generator).')
        Write-NtLog '  [MISSING] Compatible CMake: https://cmake.org/download/' 'Yellow'
    }

    $root = $null
    $smokePassed = $null
    try {
        $root = Resolve-NtVcpkgRoot -Requested $VcpkgRoot
        $state = Get-NtVcpkgState -Root $root
        if ($Mode -eq 'Install' -and $vs -and $git -and $cmake -and
            $state -in @('Empty', 'NeedsBootstrap')) {
            Repair-NtVcpkg -Root $root -Git $git.Path
            $state = Get-NtVcpkgState -Root $root
        }
        Write-NtLog "  vcpkg at $root : $state"
        if ($state -ne 'Ready') {
            $issues.Add("vcpkg is not ready at '$root' ($state).")
            if ($state -eq 'Invalid') {
                Write-NtLog '  Existing files will not be overwritten. Choose another location with -VcpkgRoot.' 'Yellow'
            }
        } else {
            # Only adjust this process and its children, not the system registry.
            $env:VCPKG_ROOT = $root
            $missing = @(Get-NtMissingSdl2Files -Root $root)
            if ($missing.Count -gt 0 -and $Mode -eq 'Install' -and $vs -and $git -and $cmake) {
                foreach ($file in $missing) { Write-NtLog "  Missing SDL2 file: $file" 'Yellow' }
                Install-NtSdl2 -Root $root
                $missing = @(Get-NtMissingSdl2Files -Root $root)
            }
            if ($missing.Count -gt 0) {
                foreach ($file in $missing) { Write-NtLog "  Missing SDL2 file: $file" 'Yellow' }
                $issues.Add('SDL2 x64-windows runtime, headers, library, or CMake package are incomplete.')
            } else {
                Write-NtLog '  [OK] SDL2 x64-windows DLL, headers, library and CMake config' 'Green'
            }
        }
    } catch {
        $issues.Add('vcpkg/SDL2 check failed: ' + $_.Exception.Message)
        Write-NtLog ($issues[$issues.Count - 1]) 'Red'
    }

    if ($issues.Count -eq 0 -and $SmokeTest) {
        Write-NtLog '  Building and running a temporary, game-independent C/SDL2 smoke test...' 'Cyan'
        $smokePassed = Test-NtNativeToolchain -CMake $cmake.Path -VisualStudio $vs -VcpkgRoot $root
        if ($smokePassed) { Write-NtLog '  [PASS] Native C/SDL2 compile, link and run' 'Green' }
        else { $issues.Add('Native C/SDL2 smoke test failed; see the build output in the log.') }
    } elseif ($SmokeTest) {
        Write-NtLog '  [SKIP] Smoke test: fix prerequisite issues first.' 'Yellow'
    } else {
        Write-NtLog '  [SKIP] Smoke test was not requested; this is a file/version check only.'
    }

    if ($issues.Count -gt 0) {
        Write-NtLog 'Toolchain is not ready:' 'Yellow'
        foreach ($issue in $issues) { Write-NtLog "  - $issue" 'Yellow' }
    } else {
        $summary = if ($smokePassed -eq $true) { 'Toolchain ready; smoke test passed.' } else { 'Prerequisite checks passed; a build was not tested.' }
        Write-NtLog $summary 'Green'
    }
    $gitPath = if ($git) { $git.Path } else { $null }
    $cmakePath = if ($cmake) { $cmake.Path } else { $null }
    return [pscustomobject]@{
        Ready = ($issues.Count -eq 0)
        Issues = @($issues.ToArray())
        VisualStudio = $vs
        Git = $gitPath
        CMake = $cmakePath
        VcpkgRoot = $root
        SmokePassed = $smokePassed
    }
}

Export-ModuleMember -Function Invoke-NativeToolchain
