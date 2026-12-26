$ErrorActionPreference = 'Stop'
function Get-ArenaTool($Name, $Url, $Digest) {
    $folder = Join-Path $PSScriptRoot ".tools\$Name"
    $archive = "$folder.zip"
    if (!(Test-Path $archive)) { Invoke-WebRequest -Uri $Url -OutFile $archive -UseBasicParsing }
    if ((Get-FileHash $archive).Hash -ne $Digest) { throw "Invalid SHA256: $archive" }
    Expand-Archive -LiteralPath $archive -DestinationPath $folder -Force
}
New-Item -ItemType Directory -Path "$PSScriptRoot\.tools" -Force | Out-Null
Get-ArenaTool rojo-7.8.1 https://github.com/rojo-rbx/rojo/releases/download/v7.8.1/rojo-7.8.1-windows-x86_64.zip 24e97b03021afe7a24f32823098bb32b050f79b861d2eeb7247c1e491f146ee4
Get-ArenaTool luau-0.751 https://github.com/luau-lang/luau/releases/download/0.751/luau-windows.zip 07381c4c45006cbf4e26082729163ad89a7dea41430430c5dbb1322ab99e1752
