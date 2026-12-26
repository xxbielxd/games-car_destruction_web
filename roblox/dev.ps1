# Windows PowerShell 5.1 and PowerShell 7. Run from any directory.
[CmdletBinding()]
param([switch]$Check)

$ErrorActionPreference = 'Stop'
$rojo = Join-Path $PSScriptRoot '.tools\rojo-7.8.1\rojo.exe'
$plugin = Join-Path $env:LOCALAPPDATA 'Roblox\Plugins\RojoManagedPlugin.rbxm'
$place = Join-Path $PSScriptRoot 'build\Arena.rbxlx'
$project = Join-Path $PSScriptRoot 'default.project.json'
$port = 34872

function Test-ArenaServer {
    $listeners = @(Get-NetTCPConnection -LocalPort $port -State Listen -ErrorAction SilentlyContinue)
    if (!$listeners.Count) { return $false }
    $owner = Get-CimInstance Win32_Process -Filter "ProcessId = $($listeners[0].OwningProcess)"
    $projectPattern = '\sserve\s+"?(?:' + [regex]::Escape($project) + '|roblox[\\/]default\.project\.json)"?(?:\s|$)'
    if ($listeners.Count -ne 1 -or $listeners[0].LocalAddress -ne '127.0.0.1' -or
        $owner.ExecutablePath -ne $rojo -or $owner.CommandLine -notmatch $projectPattern) {
        throw "Porta $port ocupada por outro servidor. Confira o projeto antes de conectar."
    }
    $response = Invoke-WebRequest -UseBasicParsing -Uri "http://127.0.0.1:$port/api/rojo" -TimeoutSec 3
    if ($response.StatusCode -ne 200) { throw 'Rojo nao respondeu.' }
    return $true
}

$running = Test-ArenaServer
if ($Check) {
    foreach ($path in $rojo,$plugin,$place,$project) {
        if (!(Test-Path -LiteralPath $path -PathType Leaf)) { throw "Ausente: $path" }
    }
    if (!$running) { throw 'Inicie Abrir Arena.cmd antes de verificar.' }
    Write-Host "OK - Arena, plugin e servidor local na porta $port."
    return
}

if (!(Test-Path -LiteralPath $rojo) -or !(Test-Path "$PSScriptRoot\.tools\luau-0.751\luau.exe")) {
    & "$PSScriptRoot\setup.ps1"
}
if (!(Test-Path -LiteralPath $plugin)) {
    & $rojo plugin install
    if ($LASTEXITCODE) { throw 'Falha ao instalar o plugin Rojo.' }
}
if (!(Test-Path -LiteralPath $place)) { & "$PSScriptRoot\build.ps1" }

$open = Get-Process -Name RobloxStudioBeta -ErrorAction SilentlyContinue |
    Where-Object { $_.MainWindowTitle -eq "$place - Roblox Studio" }
if (!$open) { Start-Process -FilePath $place }
if ($running) {
    Write-Host 'O Rojo da Arena ja esta ativo.'
    return
}
Write-Host "Deixe esta janela aberta. No Studio, use Plugins > Rojo > Connect em localhost:$port."
Write-Host 'F5 joga. Shift+F5 volta ao editor. Feche esta janela para parar o Rojo.'
& $rojo serve $project --address 127.0.0.1 --port $port
if ($LASTEXITCODE) { throw 'Servidor Rojo encerrado com erro.' }
