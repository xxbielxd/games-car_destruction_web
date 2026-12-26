$ErrorActionPreference = 'Stop'
Push-Location -LiteralPath $PSScriptRoot -StackName ArenaBuild
try {
    New-Item -ItemType Directory -Path build -Force | Out-Null
    & .\tests\dev.test.ps1
    $tests = @(Get-ChildItem .\tests\*.test.luau)
    if (!$tests.Count) { throw 'No tests found' }
    foreach ($test in $tests) {
        & .\.tools\luau-0.751\luau.exe $test.FullName
        if ($LASTEXITCODE) { throw "Test failed: $test" }
    }
    Get-ChildItem src,experiment,tests/studio -Filter *.luau -Recurse | ForEach-Object {
        & .\.tools\luau-0.751\luau-compile.exe --null $_.FullName
        if ($LASTEXITCODE) { throw "Compile failed: $_" }
    }
    & .\.tools\rojo-7.8.1\rojo.exe build default.project.json -o build/Arena.rbxlx
    if ($LASTEXITCODE) { throw 'Rojo build failed' }
    & .\.tools\rojo-7.8.1\rojo.exe build raycer.project.json -o build/Arena-Raycer.rbxlx
    if ($LASTEXITCODE) { throw 'Rojo Raycer build failed' }
    & .\.tools\rojo-7.8.1\rojo.exe build tests/t06.project.json -o build/Arena-T06.rbxlx
    if ($LASTEXITCODE) { throw 'Rojo T06 build failed' }
    foreach ($file in 'Arena','Arena-Raycer','Arena-T06') {
        $hasFixture = Select-String -LiteralPath "build/$file.rbxlx" -Pattern 'name="Name">StudioDuel</string>' -Quiet -SimpleMatch
        if ([bool]$hasFixture -ne ($file -eq 'Arena-T06')) { throw "T06 isolation failed in $file" }
    }
} finally {
    Pop-Location -StackName ArenaBuild
}
