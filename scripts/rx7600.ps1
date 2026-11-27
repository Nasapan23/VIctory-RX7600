# RX 7600 starting profile. Performance remains unmeasured on this machine.
[CmdletBinding()]
param(
    [ValidateSet('Check', 'Build', 'Prepare', 'Play')][string]$Mode = 'Check',
    [string]$Exe,
    [ValidateRange(1, 16)][int]$Jobs = 1,
    [switch]$Safe,
    [switch]$Plan
)
$ErrorActionPreference = 'Stop'
$root = Split-Path -Parent $PSScriptRoot
$binary = Join-Path $root 'target\diag\victory.exe'
# Keep upstream's automatic VRAM limits and renderer settings for the baseline.
$settings = @{
    VICTORY_BVH_BUILDER = '0'
    VICTORY_KBM_GTA = '1'
}
if ($Plan) {
    [pscustomobject]@{
        mode = $Mode
        console = 'series-s'
        display = '1920x1080'
        presentation = 'native'
        ray_tracing = $false
        frame_generation = $false
        safe = [bool]$Safe
        build = $binary
        executable = $Exe
        settings = $settings
    } | ConvertTo-Json -Depth 3
    return
}
Push-Location $root
try {
    if ($Mode -eq 'Build') {
        & cargo build --locked --profile diag -p victory --features diagnostics --jobs $Jobs
        if ($LASTEXITCODE -ne 0) { throw 'Build failed.' }
        return
    }
    if (-not (Test-Path -LiteralPath $binary -PathType Leaf)) { throw 'Build first: .\scripts\rx7600.ps1 -Mode Build' }
    if (-not $Exe -or -not (Test-Path -LiteralPath $Exe -PathType Leaf)) { throw 'Supply -Exe with the path to your game executable.' }
    $Exe = (Resolve-Path -LiteralPath $Exe).ProviderPath
    $gameDir = Split-Path -Parent $Exe
    foreach ($archive in @('appdata0.rpf', 'shaders.rpf', 'common.rpf', 'levels.rpf')) {
        if (-not (Test-Path -LiteralPath (Join-Path $gameDir $archive) -PathType Leaf)) { throw "Missing game archive: $archive" }
    }
    & $binary config
    if ($LASTEXITCODE -ne 0) { throw 'Configuration check failed.' }
    switch ($Mode) {
        'Check' {
            & $binary inspect $Exe
            if ($LASTEXITCODE -ne 0) { throw 'Executable inspection failed.' }
        }
        'Prepare' {
            & $binary shaders (Join-Path $gameDir 'shaders.rpf') --jobs $Jobs
            if ($LASTEXITCODE -ne 0) { throw 'Shader preparation failed.' }
        }
        'Play' {
            $os = Get-CimInstance Win32_OperatingSystem
            $availableGiB = [double]$os.FreePhysicalMemory / 1MB
            $commitHeadroomGiB = [double]$os.FreeVirtualMemory / 1MB
            if ($availableGiB -lt 8 -or $commitHeadroomGiB -lt 24) {
                throw ('Insufficient memory headroom: {0:N1} GiB RAM and {1:N1} GiB commit free. Close other applications; this profile requires at least 8 and 24 GiB respectively before launch.' -f $availableGiB, $commitHeadroomGiB)
            }
            & (Join-Path $PSScriptRoot 'play.ps1') -Exe $Exe -ConsoleProfile series-s -Build diag -Safe:$Safe -More $settings
            if ($LASTEXITCODE -ne 0) { throw "Game process exited with code $LASTEXITCODE." }
        }
    }
} finally { Pop-Location }
