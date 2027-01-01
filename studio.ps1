<#
.SYNOPSIS
  Opens the studio for a film, and rebuilds whenever a file in engine/ or films/ is saved.
.EXAMPLE
  .\studio.ps1 first_beat
.EXAMPLE
  .\studio.ps1 daily_menu -Data films/daily-menu/assets/menu.json -Pick 2
#>
param(
    [Parameter(Mandatory)][ValidatePattern('^[a-z][a-z0-9_]*$')][string]$Film,
    [ValidateRange(1, 65535)][int]$Port = 4477,
    [string]$Audio = '',
    [string]$Data = '',
    [ValidateRange(1, 1000000)][int]$Pick = 1
)
$ErrorActionPreference = 'Stop'
Set-Location $PSScriptRoot
$blood = (Get-Command blood -ErrorAction SilentlyContinue).Source
if (-not $blood) { $blood = Join-Path $HOME '.blood\bin\blood.exe' }
if (-not (Test-Path $blood)) { throw 'blood was not found. Install Blood or add it to PATH.' }
New-Item -ItemType Directory -Force out | Out-Null
$version = if ($Data) { @('--data', "`"$Data`"", '--pick', $Pick) } else { @() }

function Get-Stamp {
    $files = Get-ChildItem engine, films -Recurse -File
    ($files | ForEach-Object { "$($_.FullName)|$($_.LastWriteTimeUtc.Ticks)" }) -join "`n"
}

# Windows locks a running .exe, so builds alternate between two names.
$server = $null; $slot = 0; $seen = ''
try {
    while ($true) {
        $now = Get-Stamp
        if ($now -ne $seen) {
            $seen = $now
            $exe = Join-Path $PSScriptRoot "out\studio-$Film-$slot.exe"
            Write-Host "Building $Film..."
            & $blood build "$Film.main" -o $exe
            # Draw one frame first, so a broken picture or subtitle file cannot replace a working studio.
            if ($LASTEXITCODE -eq 0) { & $exe --still 0 -o "out\studio-$Film.png" @(if ($Data) { '--data', $Data, '--pick', $Pick }) | Out-Null }
            if ($LASTEXITCODE -eq 0) {
                $first = $null -eq $server
                if ($server -and -not $server.HasExited) { Stop-Process -Id $server.Id; $server.WaitForExit() }
                $arguments = @('--studio', '--port', $Port) + $version
                if ($Audio) { $arguments += @('--audio', "`"$Audio`"") }
                $server = Start-Process $exe -ArgumentList $arguments -NoNewWindow -PassThru
                $null = $server.Handle # Without this, ExitCode stays empty.
                $slot = 1 - $slot
                if ($first) { Start-Sleep -Milliseconds 500; if (-not $server.HasExited) { Start-Process "http://127.0.0.1:$Port" } }
            } else { Write-Host 'That did not work. Fix it and save; until then the studio keeps the last working version.' -ForegroundColor Yellow }
        }
        if ($server -and $server.HasExited) { throw "The studio stopped (code $($server.ExitCode))." }
        Start-Sleep -Milliseconds 400
    }
} finally {
    if ($server -and -not $server.HasExited) { Stop-Process -Id $server.Id }
}
