<#
.SYNOPSIS
  Buka studio untuk sebuah film, dan bangun ulang setiap kali file di engine/ atau films/ disimpan.
.EXAMPLE
  .\studio.ps1 first_beat
#>
param(
    [Parameter(Mandatory)][ValidatePattern('^[a-z][a-z0-9_]*$')][string]$Film,
    [ValidateRange(1, 65535)][int]$Port = 4477,
    [string]$Audio = ''
)
$ErrorActionPreference = 'Stop'
Set-Location $PSScriptRoot
$blood = (Get-Command blood -ErrorAction SilentlyContinue).Source
if (-not $blood) { $blood = Join-Path $HOME '.blood\bin\blood.exe' }
if (-not (Test-Path $blood)) { throw 'blood tidak ditemukan. Pasang Blood atau tambahkan ke PATH.' }
New-Item -ItemType Directory -Force out | Out-Null

function Get-Stamp {
    $files = Get-ChildItem engine, films -Recurse -File
    ($files | ForEach-Object { "$($_.FullName)|$($_.LastWriteTimeUtc.Ticks)" }) -join "`n"
}

# Windows mengunci .exe yang sedang jalan, jadi build bergantian di antara dua nama.
$server = $null; $slot = 0; $seen = ''
try {
    while ($true) {
        $now = Get-Stamp
        if ($now -ne $seen) {
            $seen = $now
            $exe = Join-Path $PSScriptRoot "out\studio-$Film-$slot.exe"
            Write-Host "Membangun $Film..."
            & $blood build "$Film.main" -o $exe
            if ($LASTEXITCODE -eq 0) {
                $first = $null -eq $server
                if ($server -and -not $server.HasExited) { Stop-Process -Id $server.Id; $server.WaitForExit() }
                $arguments = @('--studio', '--port', $Port)
                if ($Audio) { $arguments += @('--audio', "`"$Audio`"") }
                $server = Start-Process $exe -ArgumentList $arguments -NoNewWindow -PassThru
                $slot = 1 - $slot
                if ($first) { Start-Sleep -Milliseconds 500; if (-not $server.HasExited) { Start-Process "http://127.0.0.1:$Port" } }
            } else { Write-Host 'Build gagal. Studio tetap menampilkan versi terakhir.' -ForegroundColor Yellow }
        }
        if ($server -and $server.HasExited) { throw "Studio berhenti (kode $($server.ExitCode))." }
        Start-Sleep -Milliseconds 400
    }
} finally {
    if ($server -and -not $server.HasExited) { Stop-Process -Id $server.Id }
}
