# No Studio actions or process creation. Exercise the real launcher with local doubles.
$ErrorActionPreference = 'Stop'
$root = Split-Path -Parent $PSScriptRoot
$launcher = Join-Path $root 'dev.ps1'
$exe = Join-Path $root '.tools\rojo-7.8.1\rojo.exe'
$cmdLine = '"' + $exe + '" serve "' + (Join-Path $root 'default.project.json') + '" --address 127.0.0.1'
function Get-NetTCPConnection { [pscustomobject]@{ OwningProcess = 42; LocalAddress = '127.0.0.1' } }
function Get-CimInstance { [pscustomobject]@{ ExecutablePath = $exe; CommandLine = $cmdLine } }
function Invoke-WebRequest { [pscustomobject]@{ StatusCode = 200 } }
function Test-Path { return $true }
function Get-Process { if ($alreadyOpen) { [pscustomobject]@{MainWindowTitle = "$root\build\Arena.rbxlx - Roblox Studio"} } }
function Start-Process { param($FilePath)
    if ($FilePath -ne "$root\build\Arena.rbxlx") { throw 'Wrong place' }
    $trace.launches++
}
$trace = @{launches=0}
$alreadyOpen = $false
& $launcher
$alreadyOpen = $true
& $launcher
if ($trace.launches -ne 1) { throw 'Duplicate or missing launch' }
$cmdLine = 'rojo serve C:\other\default.project.json'
try {
    & $launcher
    throw 'Accepted a different project'
} catch {
    if ($_.Exception.Message -notlike 'Porta 34872 ocupada*') { throw }
}
Write-Host 'Launcher: Arena, reuse and port conflict OK'
