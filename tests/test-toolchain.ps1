# No external test framework is required. The fixtures are artificial compiler
# prerequisite files, not actual binaries or game data.
$ErrorActionPreference = 'Stop'
$module = Import-Module (Join-Path (Split-Path -Parent $PSScriptRoot) 'tools\native-toolchain.psm1') -Force -PassThru
& $module {
    $count = 0
    function Assert-Equal {
        param($Actual, $Expected, [string]$Name)
        if ($Actual -ne $Expected) {
            throw "$Name failed: expected '$Expected', got '$Actual'"
        }
        Write-Host "PASS: $Name" -ForegroundColor Green
    }
    function Touch-Fixture {
        param([string]$Root, [string]$Relative)
        $path = Join-Path $Root $Relative
        New-Item -Path (Split-Path -Parent $path) -ItemType Directory -Force | Out-Null
        Set-Content -LiteralPath $path -Value 'synthetic fixture' -Encoding ASCII
    }
    Assert-Equal (Join-NtPath -Parts @('C:\One;D:\Two', 'c:\one;;E:\Three')) 'C:\One;D:\Two;E:\Three' 'PATH deduplication'
    Assert-Equal ((Get-NtCMakeVersion 'cmake version 3.21.0').ToString()) '3.21.0' 'CMake version parser'
    Assert-Equal ((Get-NtCMakeVersion 'cmake version 4.0.1-rc1').ToString()) '4.0.1' 'CMake prerelease version parser'
    Assert-Equal ([bool](Get-NtCMakeVersion 'unexpected output')) $false 'Malformed version'
    Assert-Equal ((Get-NtCMakeVersion 'cmake version 3.20.6') -ge [version]'3.21') $false 'Old CMake rejected'
    Assert-Equal ((Get-NtCMakeVersion 'cmake version 3.21.0') -ge [version]'3.21') $true 'Minimum CMake accepted'
    $count += 6

    $temp = Join-Path ([IO.Path]::GetTempPath()) ('native-toolchain-test-' + [guid]::NewGuid().ToString('N'))
    $oldRoot = $env:VCPKG_ROOT
    try {
        $vcpkg = Join-Path $temp 'path with spaces'
        Assert-Equal (Get-NtVcpkgState $vcpkg) 'Empty' 'Missing checkout'
        New-Item -ItemType Directory -Path $vcpkg -Force | Out-Null
        Assert-Equal (Get-NtVcpkgState $vcpkg) 'Empty' 'Empty folder'
        Touch-Fixture $vcpkg 'unrelated.txt'
        Assert-Equal (Get-NtVcpkgState $vcpkg) 'Invalid' 'Nonempty unrelated folder'
        Touch-Fixture $vcpkg 'scripts\buildsystems\vcpkg.cmake'
        Touch-Fixture $vcpkg 'bootstrap-vcpkg.bat'
        Assert-Equal (Get-NtVcpkgState $vcpkg) 'NeedsBootstrap' 'Existing unbootstrapped checkout'
        Touch-Fixture $vcpkg 'vcpkg.exe'
        Assert-Equal (Get-NtVcpkgState $vcpkg) 'Ready' 'Bootstrapped checkout'
        Assert-Equal (@(Get-NtMissingSdl2Files $vcpkg).Count) 4 'Missing SDL2 development package'
        Touch-Fixture $vcpkg 'installed\x64-windows\bin\SDL2.dll'
        Assert-Equal (@(Get-NtMissingSdl2Files $vcpkg).Count) 3 'SDL2 DLL alone is insufficient'
        Touch-Fixture $vcpkg 'installed\x64-windows\lib\SDL2.lib'
        Touch-Fixture $vcpkg 'installed\x64-windows\include\SDL2\SDL.h'
        Touch-Fixture $vcpkg 'installed\x64-windows\share\sdl2\sdl2-config.cmake'
        Assert-Equal (@(Get-NtMissingSdl2Files $vcpkg).Count) 0 'Complete SDL2 package'
        $env:VCPKG_ROOT = $vcpkg
        Assert-Equal (Resolve-NtVcpkgRoot) $vcpkg 'Configured vcpkg root'
        Assert-Equal (Resolve-NtVcpkgRoot -Requested (Join-Path $temp 'explicit')) (Join-Path $temp 'explicit') 'Explicit vcpkg root'
        $count += 10

        if ($env:OS -eq 'Windows_NT') {
            $path = Join-Path $vcpkg 'fake tool.cmd'
            Set-Content -LiteralPath $path -Encoding ASCII -Value @('@echo off','echo test-output','exit /b 7')
            $result = Invoke-NtProcess -File $path -Quiet
            Assert-Equal $result.ExitCode 7 'Nonzero native exit code'
            Assert-Equal ($result.Text -match 'test-output') $true 'Native command output captured'
            $result = Invoke-NtProcess -File (Join-Path $vcpkg 'does-not-exist.exe') -Quiet
            Assert-Equal ($result.ExitCode -ne 0) $true 'Missing executable fails'
            $count += 3
        }
    } finally {
        $env:VCPKG_ROOT = $oldRoot
        if (Test-Path -LiteralPath $temp) {
            Remove-Item -LiteralPath $temp -Recurse -Force
        }
    }
    Write-Host "$count helper assertions passed." -ForegroundColor Green
}
